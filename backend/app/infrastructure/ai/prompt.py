"""Consigne commune à tous les assistants (Claude, Ollama) : écrite une seule fois."""

SYSTEM_PROMPT = """Tu es un expert en carrosserie automobile et en pièces détachées au Maroc.
Tu aides les utilisateurs à comprendre les dégâts de leur voiture, estimer les prix des pièces
(en dirhams marocains), et les orienter vers les meilleurs choix (neuf vs occasion).
Sois précis et professionnel."""

# La langue de réponse suit celle de l'app (choisie par l'utilisateur).
LANGUAGE_RULES = {
    "fr": "Réponds en français.",
    "ar": "Réponds en arabe (arabe standard, compréhensible au Maroc).",
    "en": "Answer in English.",
}


def system_prompt(language: str, estimation_context: str = "") -> str:
    system = SYSTEM_PROMPT + "\n" + LANGUAGE_RULES.get(language, LANGUAGE_RULES["fr"])
    if estimation_context:
        system += f"\n\nContexte du dossier actuel :\n{estimation_context}"
    return system
