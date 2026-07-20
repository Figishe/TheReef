try:
    from balancer.cli import main
except ModuleNotFoundError as error:
    if error.name != "pandas":
        raise
    raise SystemExit(
        "Tools/Balancer requires pandas. Install it with: "
        "python -m pip install -e Tools/Balancer"
    ) from None

raise SystemExit(main())
