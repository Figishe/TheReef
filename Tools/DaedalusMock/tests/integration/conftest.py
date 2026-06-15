import warnings

import pytest

from daedalus_mock import TheReefGame, TheReefProject
from daedalus_mock.builtins import UnimplementedBuiltinWarning


@pytest.fixture(scope="session")
def reef_project() -> TheReefProject:
    return TheReefProject.load()


@pytest.fixture
def reefcoast_game(reef_project: TheReefProject) -> TheReefGame:
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", UnimplementedBuiltinWarning)
        return reef_project.new_game("REEFCOAST")
