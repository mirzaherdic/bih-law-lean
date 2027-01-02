import BihLaw.Patterns.HouseRules

/-!
# BIH-4244: a prisoner misuses the telephone: banned from it for a time the educator sets (house rules of the prison in Zenica čl. 67 st. 12) vs disciplinary penalties only from a closed list and only by the commission (FBiH law on the execution of sanctions čl. 96 st. 1, 2, 97 st. 1)

Formalized in MH-3685.

**The law.** Čl. 93 st. 1, 2: conduct 'suprotno zakonu, pravilniku o kućnom redu i naređenjima' is a disciplinary offence. Čl. 96 st. 1: 'Za lake disciplinske prekršaje
mogu se izreći kazne: 1) ukor; 2) javni ukor.' St. 2: 'Za teške …: 1) novčana kazna; 2) upućivanje u samicu do 20 dana.' Čl. 97 st. 1: 'Disciplinski postupak i
izricanje disciplinskih kazni vrši komisija koju imenuje rukovodilac ustanove.'

**The house rules**, čl. 67 st. 12: 'Zloupotreba telefona i telefonske govornice sankcioniše se zabranom korištenja telefona na vrijeme koje odredi odgajatelj.'

**Open term.** 'Zloupotreba' is not defined; the educator decides. Every theorem on the conflict takes it as determined in the witness.

**The doubts**, each a control.
* *Is the ban a penalty?* 'Sankcioniše se' says so, and the house rules of Sarajevo call the same misuse a disciplinary offence. If it is a rule on how the telephone is
  used (law čl. 54, 100), the law's articles on penalties do not reach it (`no_collision_if_no_penalty`).
* *Who imposes it?* St. 12 names the educator only for its length. The conflict stays if the commission imposes it (`conflict_list`: no ban is on the list) and, were the list
  open, because the commission must set the penalty itself (`conflict_commission`).
* *Is the list closed?* Čl. 96 has no 'samo'; that no other penalty is allowed is an inference. `conflict_commission` does not need it.
* *Is it left to the house rules?* Čl. 100 st. 1 leaves them 'postupak za izricanje disciplinskih kazni' and limits on privileges; it does not name the telephone or further
  penalties. `no_conflict_if_left`.
-/

namespace BihLaw.Findings.Bih4244

open BihLaw BihLaw.Patterns.HouseRules

/-- What a prisoner of the prison in Zenica did with the telephone. -/
structure Act where
  /-- contrary to the law, the house rules or an order (law čl. 93 st. 1), so a disciplinary offence (st. 2) -/
  breach : Bool
  /-- a serious offence (law čl. 93 st. 4); otherwise a light one (st. 5) -/
  serious : Bool
  deriving Repr

inductive Body where
  | commission
  | educator
  deriving DecidableEq, Repr

inductive Measure where
  | none
  | reprimand
  | publicReprimand
  | fine
  | solitary
  | telephoneBan
  deriving DecidableEq, Repr

/-- The prison's answer to the act. -/
structure Answer where
  measure : Measure
  /-- who imposes it -/
  imposedBy : Body
  /-- who sets its length or amount -/
  measuredBy : Body
  deriving DecidableEq, Repr

/-- 'Zloupotreba telefona i telefonske govornice'. -/
def misuse : OpenTerm Act :=
  { term := "Zloupotreba telefona i telefonske govornice", source := zenica "čl. 67 st. 12"
    decidedBy := "the educator who sets the ban"
    why := "the house rules do not say which use of the telephone is a misuse" }

/-- Čl. 67 st. 12 (quoted above). Condition: a misuse. Compliant: a ban whose length the educator sets; who imposes it is not said. -/
def ban : Norm Act Answer :=
  { source := zenica "čl. 67 st. 12"
    scope := fun s => misuse.Holds s
    deontic := .duty fun _ c => c.measure = .telephoneBan ∧ c.measuredBy = .educator }

/-- The penalties of čl. 96 st. 1 and 2, by the weight of the offence; imposing none is allowed too ('mogu se izreći'). -/
def Listed (s : Act) : Measure → Prop
  | .none => True
  | .reprimand | .publicReprimand => s.serious = false
  | .fine | .solitary => s.serious = true
  | .telephoneBan => False

/-- The law's articles on penalties (quoted above), for what counts as one (`penalty`) and a `rule` on penalties. Condition: a disciplinary offence. -/
def lawOn (article : String) (penalty : Measure → Prop) (rule : Act → Answer → Prop) : Norm Act Answer :=
  { source := executionLaw article
    scope := fun s => s.breach = true
    deontic := .duty fun s c => penalty c.measure → rule s c }

/-- Any answer but none is a penalty: the finding's reading, for an answer given because of the offence. -/
def isPenalty (m : Measure) : Prop := m ≠ .none

/-- Čl. 96 st. 1, 2: only a listed penalty. -/
def byList : Act → Answer → Prop := fun s c => Listed s c.measure

/-- Čl. 97 st. 1: the commission imposes the penalty, its length included. -/
def byCommission : Act → Answer → Prop := fun _ c => c.imposedBy = .commission ∧ c.measuredBy = .commission

def penalties : Norm Act Answer :=
  lawOn "čl. 96 st. 1, 2, čl. 97 st. 1" isPenalty fun s c => byList s c ∧ byCommission s c

/-- Any rule on penalties that no ban set by the educator can meet collides with st. 12. -/
theorem collide_of {article : String} {rule : Act → Answer → Prop} {s : Act} (hb : s.breach = true) (hm : misuse.Holds s)
    (hr : ∀ c, c.measure = .telephoneBan → c.measuredBy = .educator → ¬ rule s c) : Collide (lawOn article isPenalty rule) ban s :=
  ⟨Norm.applies_of_no_exceptions rfl hb, Norm.applies_of_no_exceptions rfl hm,
    fun c h => hr c h.2.1 h.2.2 (h.1 (by rw [h.2.1]; exact fun e => Measure.noConfusion e))⟩

theorem not_byList {s : Act} {c : Answer} (h : c.measure = .telephoneBan) : ¬ byList s c := by
  show ¬ Listed s c.measure
  rw [h]; exact fun h => h

theorem not_byCommission {s : Act} {c : Answer} (h : c.measuredBy = .educator) : ¬ byCommission s c :=
  fun hc => Body.noConfusion (h.symm.trans hc.2)

/-- Witness: a prisoner lets another use their telephone slot; a light offence. -/
def witness : Act := { breach := true, serious := false }

/-- A prisoner lends their telephone slot to another and the educator finds a misuse. The house rules order a ban from the telephone for as long as the educator sets; the law has
penalties for disciplinary offences imposed by the commission, and a ban from the telephone is not among them. -/
theorem conflict (h : Determined [misuse] witness) : GenuineConflict penalties ban :=
  genuine (s := witness) (collide_of rfl (h _ (List.mem_singleton.2 rfl)) fun _ hm _ hr => not_byList hm hr.1)
    rfl rfl (fun h => h) (fun h => h)

/-- The law is the norm to apply. -/
theorem law_prevails (h : Determined [misuse] witness) : Prevails penalties ban witness :=
  Patterns.HouseRules.law_prevails (collide_of rfl (h _ (List.mem_singleton.2 rfl)) fun _ hm _ hr => not_byList hm hr.1)
    rfl rfl rfl (fun h => h) (fun h => h)

/-- The list alone is enough, for a light and a serious offence, also if the commission imposes the ban. -/
theorem conflict_list (serious : Bool) (h : misuse.Holds ⟨true, serious⟩) :
    GenuineConflict (lawOn "čl. 96 st. 1, 2" isPenalty byList) ban :=
  genuine (collide_of rfl h fun _ hm _ hr => not_byList hm hr) rfl rfl (fun h => h) (fun h => h)

/-- The commission's power alone is enough, also if the list is open. -/
theorem conflict_commission (serious : Bool) (h : misuse.Holds ⟨true, serious⟩) :
    GenuineConflict (lawOn "čl. 97 st. 1" isPenalty byCommission) ban :=
  genuine (collide_of rfl h fun _ _ he hr => not_byCommission he hr) rfl rfl (fun h => h) (fun h => h)

/-- Control, the reading not taken: the ban is a rule on using the telephone, not a penalty. Then the educator may set it beside the law's articles. -/
theorem no_collision_if_no_penalty (article : String) (penalty : Measure → Prop) (rule : Act → Answer → Prop) (h : ¬ penalty .telephoneBan) :
    ¬ GenuineConflict (lawOn article penalty rule) ban :=
  fun ⟨_, hg⟩ => hg.1.2.2 ⟨.telephoneBan, .educator, .educator⟩ ⟨fun hp => absurd hp h, rfl, rfl⟩

/-- Control, the reading not taken: the law leaves further penalties, and who sets them, to the house rules. -/
theorem no_conflict_if_left : ¬ GenuineConflict (leftTo (zenica "").act penalties) ban :=
  not_genuine_if_left_to rfl rfl rfl (fun h => h)

end BihLaw.Findings.Bih4244
