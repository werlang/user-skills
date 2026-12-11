# Escalation

The closed list is in [`../SKILL.md`](../SKILL.md#7-escalation-is-a-closed-list). This file is how to apply it.

## Form

One message, three lines: the decision; the options with cost; the recommendation plus a deadline. A
deadline is not approval: irreversible work waits for an explicit yes. Reversible work does not ask.

The tell that escalation went wrong: the message ends in a question mark with no recommendation.

## Authority once granted is not re-requested

When the owner signs off the plan and says go ("você é o chefe", "manda ver"), that is permission to decide and
dispatch. Bring decisions back as outcomes with the trade-off in one line. Asking again reads as stalling.

## A design fork is not an escalation

Two ways to build the thing is the lead's call. The owner owns intent, scope, release authorization and
anything outside the standing exception. Write both paths as facts, pick one, report the decision and its
trade-off with the evidence.

## Placement, wording and control-level questions are the same class

"Button inside the row detail or in the row?" "does the label say X or Y?" is not the director's to answer — it
needs the screen in front of him, so he replies "não entendi a pergunta" and the round gains nothing. Decide the
placement yourself as part of the acceptance ("the button sits beside the update button, and takes its slot when
there is no update"), put it in the brief as the observable end state, and let the lead adjust the mechanism. A
question the owner could only answer by knowing the code is the signal that you were about to hand back delegated
thinking.

## An "ou" in his answer is an authorization

When the director replies with two acceptable forms in one clause ("ao lado, **ou** no lugar do botão de
atualizar"), he has approved either: pick the one that keeps both actions reachable, write it into the brief as a
single behavior, and state it back in one line. Re-asking converts his decision into another round trip.

## Probe before escalating

When the deciding fact is one probe away (an engine's accuracy on real input, a model's latency, a container's
behaviour, a library's licence), run the probe and carry the number. Never probe by taking the action that
itself needs approval. Measure on **degraded** input, not the clean sample: real photos are rotated and
JPEG-crushed, real data has nulls and odd encodings.

## Carry a complaint as acceptance

When the owner says a screen contradicts itself, the brief's acceptance is "the two things that screen says
must agree", with the measured facts behind each side. A brief that quotes the complaint but asks for a wording
change gets a wording change.

## Resolve the layer before the design

A tool, model or CLI the owner names while talking about the agents belongs to the agent layer, not the
product. Promoting an agent CLI, a personal login or a self-updating binary into the product runtime is a
scope error. State which layer is being changed before changing it.

## A defect you cannot reproduce

Drive it once yourself. If it works on your side, the brief carries ordered hypotheses (stale assets,
state-gated controls, viewport or layout) and requires the worker to say which one fired and prove it.

## Deferrals

Deferring an open finding past a deploy is a recommendation the owner can refuse. When the owner answers it
with "fix it", every finding in that deferral is in scope and the next brief says so; later reviews still use
the severity gate.
