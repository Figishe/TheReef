# DaedalusMock Trigger Zones Design

## Goal

DaedalusMock should execute an `oCTriggerScript` function when the hero or an
NPC moves to a waypoint whose coordinates enter the trigger's world-space
bounding box.

## World Data

The ASCII `_UC.ZEN` reader extracts every `oCTriggerScript`:

- `vobName`;
- `bbox3DWS` minimum and maximum coordinates;
- `scriptFunc`;
- `filterFlags`;
- `numCanBeActivated`.

The trigger response flags use the ZenGin filter mask:

- bit `0x10`: react to the player character;
- bit `0x20`: react to NPCs.

Other filter bits, `triggerTarget`, delays, damage activation, and named-vob
filters are retained outside the supported behavior.

## Activation

Trigger processing starts after world startup and initialization. Initial NPC
insertion does not activate zones.

After a later waypoint movement:

1. DaedalusMock obtains the waypoint coordinates from the loaded waynet.
2. It determines whether the entity moved from outside to inside each trigger
   bbox.
3. It checks whether the trigger accepts PC or NPC activation.
4. It checks the remaining activation limit.
5. It calls `scriptFunc` through the existing Daedalus interpreter.

The trigger function receives the entering entity as `self`, while `hero`
continues to resolve to the player entity.

Remaining inside a bbox does not activate the trigger repeatedly. After leaving
the bbox, entering again may activate it if the activation limit allows it.

## Activation Limits

`numCanBeActivated=-1` means unlimited activations. Zero disables the trigger.
A positive value is the total number of successful activations allowed.

Activation count changes only when the script function is actually called.

## Public API

Existing movement APIs automatically process zones:

```python
game.goto_wp("WAYPOINT_INSIDE_TRIGGER")
game.world.place_npc("NPC_Rigger", "WAYPOINT_INSIDE_TRIGGER")
```

Trigger state is available for assertions:

```python
trigger = game.trigger("TRIGGER_NAME")

assert trigger.activation_count == 1
assert trigger.remaining_activations is None  # unlimited
```

## Errors

Loading fails with `WaynetFormatError` when a trigger has an invalid bbox,
missing script function, or malformed activation limit.

Moving into a trigger whose `scriptFunc` does not exist raises a clear
interpreter error.

## Testing

Synthetic tests cover ZEN parsing, PC/NPC filtering, outside-to-inside
transitions, repeated entry, and finite activation limits. An integration test
uses a real TheReef trigger and a real waypoint located inside its bbox.

## Non-Goals

- Trigger targets and chained world-vob events.
- Delay, retrigger wait, or damage activation.
- Collision volumes other than axis-aligned `bbox3DWS`.
- Continuous movement or segment/bbox intersection.
- Triggering from arbitrary coordinates without waypoint movement.
