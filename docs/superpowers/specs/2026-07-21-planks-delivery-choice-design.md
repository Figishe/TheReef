# Planks Delivery Choice Design

## Goal

Let the hero postpone carrying discovered planks without losing the mission's urgency. Every Rigger prompt must offer the same deliver-or-wait choice, while the existing Baron interception must still force immediate delivery.

## Source dialogue

The source text is the `MIS_DestroyedBridge.md` revision from Obsidian commit `2339643`. It adds these dialogue blocks:

- `planks_deliver_ready` — the affirmative choice and spoken hero line;
- `planks_deliver_pause` — the negative choice and Rigger's acknowledgement;
- `planks_deliver_reminder` — Rigger's repeated question.

The remote Obsidian commit diverges from the current local Obsidian commit after `535c3b5`. Bring the dialogue commit into the local nested repository without dropping the local balance commit. Preserve existing Markdown IDs and ordinal OutputUnit naming.

## Mission state

Add one persistent flag indicating that the hero postponed delivery and one persistent `TimerGT()` deadline. The delay is 180,000 milliseconds of active game time. Pausing the game must not advance the reminder.

The shared pending-delivery condition is:

- planks were found in the barn or grotto;
- planks have not been delivered;
- the hero has already reached the destroyed-bridge mission flow.

Choosing "wait" sets the postponed flag and moves the deadline three minutes forward. Every later negative answer resets the same deadline. Choosing "deliver" clears the postponed state and enters the existing `ZS_DeliverPlanks` flow.

Mission reset/debug helpers must clear the new flag and deadline.

## Dialogue flow

The existing discovery paths remain responsible for their unique introductory lines:

1. Rigger learns about grotto planks.
2. Rigger learns about barn planks.
3. The hero found planks while separated from Rigger.

After their introductions, all three paths expose the same affirmative and negative choices. Because `Info_AddChoice` is tied to a concrete `C_INFO` instance, each entry point may have a small choice-wiring wrapper; the callbacks, timer state, answer lines, and delivery transition remain shared.

The negative callback closes the conversation so the hero can explore normally. It does not change `PlanksFoundInBarn`, `PlanksFoundInGrotto`, `PlanksDelivered`, or start `MIS_Hunt`.

## Automatic reminder

Add a permanent important Rigger dialogue that becomes available only when:

- delivery is pending;
- the hero previously chose to wait;
- the three-minute `TimerGT()` deadline has passed.

It outputs `planks_deliver_reminder` and presents the same affirmative and negative choices. A repeated negative answer starts another three-minute interval. Normal Gothic important-dialogue proximity rules determine when Rigger can actually intercept the hero after the deadline.

## Status dialogue integration

When delivery is pending, `DIA_Rigger_DestroyedBridgeStatus_Info` must no longer output barn, grotto, or generic search guidance. After the existing hero status prompt, it redirects into the shared reminder question and the same two choices.

Before planks are found and after they are delivered, the existing status responses remain unchanged.

## Baron precedence

`DIA_Baron_PlanksFoundButNotDelivered` remains unchanged in behavior. If the hero reaches Baron with found but undelivered planks, Baron forces the existing immediate delivery path with no postponement choice. This path clears any postponed reminder state as part of entering delivery.

## Verification

Add focused DaedalusMock integration coverage for:

- each discovery entry point exposing both choices;
- negative choice leaving planks undelivered and arming a three-minute reminder;
- reminder offering both choices and resetting its deadline after another refusal;
- Rigger's status dialogue redirecting to the delivery decision only while delivery is pending;
- affirmative choice and Baron's interception both reaching the existing delivery flow;
- debug reset clearing the new reminder state.

Run the focused regression test first, then the full `Tools/DaedalusMock/tests/integration` suite. Independently validate the Markdown dialogue model and `Tools/TTS/tests` before TTS generation.

After script integration, derive the exact new OutputUnit list from the generated dialogue model/script mapping and generate TTS only for the new unapproved rows. Do not run GMBT or rebuild OutputUnits.
