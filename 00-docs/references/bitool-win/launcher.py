import sys

from app.server import main as server_main


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] in {"check-layers", "check_layers"}:
        from app.check_layers import main as check_layers_main

        raise SystemExit(check_layers_main(sys.argv[2:]))
    server_main()
