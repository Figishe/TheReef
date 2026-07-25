try:
    from balancer.cli import main
    result = main()
except ModuleNotFoundError as error:
    if error.name not in {"pandas", "daedalus_mock", "lark"}:
        raise
    raise SystemExit(
        "Tools/Balancer requires pandas and DaedalusMock. Install them with: "
        "python -m pip install -e Tools/DaedalusMock -e Tools/Balancer"
    ) from None

raise SystemExit(result)
