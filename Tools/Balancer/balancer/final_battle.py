"""Final solo duel, using a focused live NPC constructor and evaluated items."""
from __future__ import annotations

from dataclasses import replace
from functools import lru_cache
import math
import warnings

import pandas as pd
from daedalus_mock import ast
from daedalus_mock.builtins import UnimplementedBuiltinWarning
from daedalus_mock.interpreter import Interpreter
from daedalus_mock.linker import Linker, load_external_symbols
from daedalus_mock.parser import parse_document
from daedalus_mock.source_loader import SourceLoader, load_manifest

from .analysis import PROFILES, _hits_to_kill, select_armor
from .models import STAT_NAMES


def _expected_hits(hp, normal, critical, chance):
    """Exact mean successful hits to kill, including zero-damage attacks."""
    outcomes = [(damage, probability) for damage, probability in (
        (normal, 1 - chance), (critical, chance),
    ) if probability > 0]
    damaging_probability = sum(p for damage, p in outcomes if damage > 0)
    if not damaging_probability:
        return None

    @lru_cache(None)
    def remaining(health):
        if health <= 0:
            return 0.0
        return (1 + sum(p * remaining(health - damage)
                        for damage, p in outcomes if damage > 0)) / damaging_probability

    return remaining(hp)


def _duel_constructor_statements(block, conditional=False):
    allowed_calls = {"equipitem"}
    if not conditional:
        allowed_calls.update(("mdl_setvisualbody", "npc_settalentvalue"))
    for statement in block.statements:
        if isinstance(statement, ast.IfStmt):
            # Collect possible equipment for the duel scenarios without running quest logic.
            for branch in statement.branches:
                yield from _duel_constructor_statements(branch.body, conditional=True)
            if statement.else_body is not None:
                yield from _duel_constructor_statements(statement.else_body, conditional=True)
        elif isinstance(statement, ast.Assignment) and not conditional:
            target = statement.target
            if (isinstance(target, ast.Index)
                    and isinstance(target.value, ast.Name)
                    and target.value.value.casefold() in {"attribute", "protection"}):
                yield statement
        elif isinstance(statement, ast.ExprStmt):
            call = statement.expression
            if (isinstance(call, ast.Call) and isinstance(call.function, ast.Name)
                    and call.function.value.casefold() in allowed_calls):
                yield statement


def load_baron(content_root, manifest, externals):
    """Evaluate inherited stats, equipment and talents without AI side effects."""
    corpus = load_manifest(manifest)
    modules = [parse_document(doc) for doc in corpus.documents]
    documents = SourceLoader(content_root, encoding="cp1251").load_entries((
        "AI/Prototypes/NPC_Default.d", "Story/NPC/NPC_Baron.d",
    ))
    equipment = []
    body_armor = []
    talents = {}
    for doc in documents:
        module = parse_document(doc)
        declarations = []
        for declaration in module.declarations:
            if not isinstance(declaration, (ast.PrototypeDecl, ast.InstanceDecl)):
                continue
            statements = tuple(_duel_constructor_statements(declaration.body))
            declarations.append(replace(declaration, body=ast.Block(statements)))
        modules.append(replace(module, declarations=tuple(declarations)))
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", UnimplementedBuiltinWarning)
        interpreter = Interpreter(Linker(load_external_symbols(externals)).link(modules),
            host_functions={
                "EquipItem": lambda npc, item: equipment.append(item.name.upper()),
                "Mdl_SetVisualBody": lambda *args: body_armor.append(args[-1].name.upper()),
                "Npc_SetTalentValue": lambda npc, talent, value: talents.__setitem__(int(talent), int(value)),
            })
        npc = next(npc for npc in interpreter.instances("C_NPC") if npc.name.upper() == "NPC_BARON")
    constant = lambda name: int(interpreter.get_global(name))
    return {
        "hitpoints": int(npc["attribute"][constant("ATR_HITPOINTS_MAX")]),
        "strength": int(npc["attribute"][constant("ATR_STRENGTH")]),
        "protection": {kind: int(npc["protection"][constant(f"PROT_{kind.upper()}")])
                       for kind in ("edge", "blunt", "point")},
        "equipment": equipment,
        "armor": body_armor[-1],
        "melee_critical_chance": talents[constant("NPC_TALENT_1H")] / 100,
        "ranged_critical_chance": talents[constant("NPC_TALENT_CROSSBOW")] / 100,
    }


def build_final_battle_frame(progression, weapons, definitions, armors, placed_armors, config, baron):
    final = progression.sort_values("stage_order").iloc[-1]
    profiles = {}
    for profile, _ in PROFILES:
        profiles[profile] = {stat: int(final[f"{profile}_{stat}_exit"]) for stat in STAT_NAMES}
    baron_armor = armors[baron["armor"]]
    equipped = [definitions[name] for name in baron["equipment"]]
    rows = []
    for scenario, ranged in (("crossbow_returned", True), ("no_crossbow_melee", False)):
        enemy_weapon = next(w for w in equipped if (w.damage_type == "point") == ranged)
        incoming_normal = enemy_weapon.damage + (0 if ranged else baron["strength"])
        incoming_critical = incoming_normal + enemy_weapon.damage
        chance = baron["ranged_critical_chance" if ranged else "melee_critical_chance"]
        for profile, stats in profiles.items():
            player_armor = select_armor(placed_armors, final.stage_order, profile, enemy_weapon.damage_type)
            defense = stats["protection"] + (
                int(player_armor[f"protection_{enemy_weapon.damage_type}"]) if player_armor is not None else 0
            )
            incoming = [max(power - defense, 0) for power in (incoming_normal, incoming_critical)]
            for attack_kind in ("melee", "point"):
                candidates = weapons[
                    (weapons.stage_order <= final.stage_order)
                    & (weapons.damage_type.isin(("point",) if attack_kind == "point" else ("edge", "blunt")))
                    & (weapons.required_value <= stats["dexterity" if attack_kind == "point" else "strength"])
                    & (weapons.required_dexterity <= stats["dexterity"])
                ].drop_duplicates("instance")
                choices = []
                crit = config.ranged_critical_chance if attack_kind == "point" else config.melee_critical_chance
                for weapon in candidates.itertuples():
                    protection = baron["protection"][weapon.damage_type] + getattr(baron_armor, f"protection_{weapon.damage_type}")
                    power = weapon.damage + (0 if attack_kind == "point" else stats["strength"])
                    normal = max(power - protection, 0)
                    critical = max(power + weapon.damage - protection, 0)
                    expected = normal * (1 - crit) + critical * crit
                    choices.append((expected * weapon.attacks_per_minute / 60, expected, weapon.instance, normal, critical))
                if not choices:
                    choices = [(0, 0, "NONE", 0, 0)]
                dps, expected, weapon, normal, critical = max(choices)
                for health_fraction in (1.0, 0.75):
                    hp = math.floor(baron["hitpoints"] * health_fraction)
                    rows.append({
                        "scenario": scenario, "profile": profile,
                        "strength": stats["strength"], "dexterity": stats["dexterity"],
                        "player_hp": stats["max_hp"], "player_armor": player_armor["instance"] if player_armor is not None else "NONE",
                        "player_defense": defense, "baron_hp": hp,
                        "baron_weapon": enemy_weapon.instance, "baron_critical_chance": chance,
                        "baron_normal_damage": incoming[0], "baron_critical_damage": incoming[1],
                        "hits_to_kill_player_normal": _hits_to_kill(stats["max_hp"], incoming[0]),
                        "hits_to_kill_player_critical": _hits_to_kill(stats["max_hp"], incoming[1]),
                        "expected_hits_to_kill_player": _expected_hits(stats["max_hp"], *incoming, chance),
                        "hits_player_can_survive_normal": (_hits_to_kill(stats["max_hp"], incoming[0]) - 1) if incoming[0] else None,
                        "attack_kind": attack_kind, "player_weapon": weapon,
                        "player_critical_chance": crit,
                        "player_normal_damage": normal, "player_critical_damage": critical,
                        "hits_to_kill_baron_normal": _hits_to_kill(hp, normal),
                        "hits_to_kill_baron_critical": _hits_to_kill(hp, critical),
                        "expected_hits_to_kill_baron": _expected_hits(hp, normal, critical, crit),
                        "expected_damage": expected, "expected_dps": dps,
                    })
    return pd.DataFrame(rows)
