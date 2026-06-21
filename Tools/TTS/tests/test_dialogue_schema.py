import pytest

from model.dialogue_schema import (
    compose_section_id,
    parse_actor_token,
    validate_uid,
)


def test_main_section_uses_dialogue_uid_without_suffix():
    assert compose_section_id("camp_reached", "main") == "camp_reached"


def test_nested_section_appends_suffix():
    assert compose_section_id("camp_reached", "stay_here") == "camp_reached_stay_here"


def test_compact_speaker_and_mood_token():
    assert parse_actor_token("К!") == ("RIGGER", "rage")


def test_longest_speaker_alias_wins():
    assert parse_actor_token("Кр.") == ("MOLERAT", "neutral")


@pytest.mark.parametrize("uid", ["Camp_reached", "camp-reached", "camp reached", "камп"])
def test_uid_must_be_lowercase_ascii_snake_case(uid):
    with pytest.raises(ValueError, match="snake_case"):
        validate_uid(uid)


@pytest.mark.parametrize("token", ["X.", "Б", "Бx"])
def test_actor_token_rejects_unknown_or_incomplete_values(token):
    with pytest.raises(ValueError, match="actor token"):
        parse_actor_token(token)
