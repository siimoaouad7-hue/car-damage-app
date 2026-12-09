"""Vérification des jetons Firebase, sans réseau : on signe nos propres jetons
avec une clé de test et on remplace le téléchargement des clés de Google."""
import datetime as dt
import time

import pytest
from cryptography import x509
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import rsa
from cryptography.x509.oid import NameOID
from google.auth import crypt, jwt
from google.oauth2 import id_token

from app.domain.exceptions import InvalidTokenError
from app.infrastructure.security.firebase_verifier import FirebaseTokenVerifier

PROJECT = "mascan-b1549"
_key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
_name = x509.Name([x509.NameAttribute(NameOID.COMMON_NAME, "test")])
_now = dt.datetime.now(dt.timezone.utc)
_cert = (x509.CertificateBuilder().subject_name(_name).issuer_name(_name)
         .public_key(_key.public_key()).serial_number(1)
         .not_valid_before(_now - dt.timedelta(days=1)).not_valid_after(_now + dt.timedelta(days=1))
         .sign(_key, hashes.SHA256()))
_signer = crypt.RSASigner.from_string(
    _key.private_bytes(serialization.Encoding.PEM, serialization.PrivateFormat.PKCS8,
                       serialization.NoEncryption()), key_id="k1")


@pytest.fixture(autouse=True)
def _google_keys(monkeypatch):
    pem = _cert.public_bytes(serialization.Encoding.PEM).decode()
    monkeypatch.setattr(id_token, "_fetch_certs", lambda *_: {"k1": pem})


def _token(**overrides) -> str:
    now = int(time.time())
    claims = {"iss": f"https://securetoken.google.com/{PROJECT}", "aud": PROJECT, "sub": "uid-1",
              "iat": now, "exp": now + 3600, "email": "Ali@B.ma", "email_verified": True}
    claims.update(overrides)
    return jwt.encode(_signer, claims).decode()


def test_valid_token_gives_the_identity():
    who = FirebaseTokenVerifier(PROJECT).verify(_token())
    assert (who.uid, who.email, who.email_verified) == ("uid-1", "ali@b.ma", True)


@pytest.mark.parametrize("token", [
    "", "nope",
    _token(aud="autre-projet"),
    _token(iss="https://securetoken.google.com/autre-projet"),
    _token(exp=int(time.time()) - 3600, iat=int(time.time()) - 7200),  # expiré
    _token(sub=""),
])
def test_bad_tokens_are_refused(token):
    with pytest.raises(InvalidTokenError):
        FirebaseTokenVerifier(PROJECT).verify(token)


def test_token_signed_with_another_key_is_refused():
    other = rsa.generate_private_key(public_exponent=65537, key_size=2048)
    signer = crypt.RSASigner.from_string(
        other.private_bytes(serialization.Encoding.PEM, serialization.PrivateFormat.PKCS8,
                            serialization.NoEncryption()), key_id="k1")
    now = int(time.time())
    forged = jwt.encode(signer, {"iss": f"https://securetoken.google.com/{PROJECT}", "aud": PROJECT,
                                 "sub": "uid-1", "iat": now, "exp": now + 3600}).decode()
    with pytest.raises(InvalidTokenError):
        FirebaseTokenVerifier(PROJECT).verify(forged)


def _unsigned(**overrides) -> str:
    """Jeton comme ceux de l'émulateur Firebase : algorithme « none », pas de signature."""
    import base64
    import json as _json

    now = int(time.time())
    claims = {"iss": f"https://securetoken.google.com/{PROJECT}", "aud": PROJECT, "sub": "emu-1",
              "iat": now, "exp": now + 3600, "email": "test@mascan.test", "email_verified": True}
    claims.update(overrides)
    enc = lambda d: base64.urlsafe_b64encode(_json.dumps(d).encode()).rstrip(b"=").decode()
    return f'{enc({"alg": "none", "typ": "JWT"})}.{enc(claims)}.'


def test_emulateur_accepte_son_jeton_non_signe_mais_controle_projet_et_expiration():
    from app.infrastructure.security.firebase_verifier import FirebaseEmulatorTokenVerifier

    emu = FirebaseEmulatorTokenVerifier(PROJECT)
    assert emu.verify(_unsigned()).uid == "emu-1"
    for bad in (_unsigned(aud="autre-projet"), _unsigned(exp=int(time.time()) - 10), _unsigned(sub="")):
        with pytest.raises(InvalidTokenError):
            emu.verify(bad)


def test_jeton_non_signe_refuse_hors_emulateur():
    with pytest.raises(InvalidTokenError):
        FirebaseTokenVerifier(PROJECT).verify(_unsigned())


def test_emulateur_interdit_en_production():
    from app.core.config import Settings
    from app.core.container import build_services

    s = Settings(DATABASE_URL="sqlite://", CLOUDINARY_CLOUD_NAME="x", CLOUDINARY_API_KEY="",
                 CLOUDINARY_API_SECRET="", DAMAGE_DETECTOR="mock", _env_file=None,
                 FIREBASE_AUTH_EMULATOR_HOST="localhost:9099", ENVIRONMENT="production")
    with pytest.raises(RuntimeError):
        build_services(s)
