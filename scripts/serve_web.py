"""Sert mobile/build/web en local SANS cache navigateur.

http.server n'envoie pas de Cache-Control : le navigateur peut alors garder
une ancienne version de main.dart.js après un rebuild. Ici chaque requête
demande au navigateur de revalider : un simple rechargement suffit.

Usage : python serve_web.py <dossier> <port>
"""
import functools
import sys
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer


class NoCacheHandler(SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cache-Control", "no-cache, no-store, must-revalidate")
        self.send_header("Pragma", "no-cache")
        self.send_header("Expires", "0")
        super().end_headers()


def main() -> None:
    directory, port = sys.argv[1], int(sys.argv[2])
    handler = functools.partial(NoCacheHandler, directory=directory)
    with ThreadingHTTPServer(("127.0.0.1", port), handler) as server:
        print(f"App web servie sans cache sur http://localhost:{port}/")
        server.serve_forever()


if __name__ == "__main__":
    main()
