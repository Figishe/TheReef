try:
    from balancer.cli import main
    result = main()
except ModuleNotFoundError as error:
    if error.name not in {"pandas", "daedalus_mock", "lark"}:
        raise
    raise SystemExit(
        "Tools/Balancer requires its dedicated environment. Run: "
        "py -3.12 -m venv Tools/Balancer/.venv ; then: "
        "Tools/Balancer/.venv/Scripts/python.exe -m pip install "
        "-e Tools/DaedalusMock -e Tools/Balancer"
    ) from None

raise SystemExit(result)
