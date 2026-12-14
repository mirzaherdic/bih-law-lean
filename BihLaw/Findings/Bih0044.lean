import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0044: lawsuit against a transfer decision time-barred one year from delivery (Pravilnik čl. 7 st. 4) vs filed within 30 days of receipt of the final decision (čl. 13 st. 2)

Pravilnik o internom premještaju i raspoređivanju zaposlenika u institucijama Bosne i Hercegovine
(Službeni glasnik BiH 19/12). Rejected candidate, proved here (MH-72).

An employee sues before the Court of BiH against a decision on internal transfer. čl. 7 st. 4 lets the
right to sue lapse one year from delivery of the decision; čl. 13 st. 2 requires the suit within 30
days of receipt of the final decision and never later than a year from its adoption. A suit against a
final decision filed on day 60 after its receipt collides (`collide`): the Court may hear it under čl. 7
st. 4 and may not under čl. 13 st. 2.

The cases are nested. čl. 7 st. 4 covers every suit against a transfer decision, final or not: čl. 7
st. 3 lets the employee seek protection before the Court while an appeal to the head of the body is
pending ('Podnošenje žalbe … ne sprečava zaposlenika da traži zaštitu povrijeđenog prava pred Sudom
Bosne i Hercegovine'). čl. 13 st. 2 covers only suits against final decisions ('konačne odluke o
premještaju'). It is strictly narrower, in the same act, with no clause on priority, so *lex
specialis* settles the collision for čl. 13 st. 2 (`settled`): a suit against a final transfer decision
is due within its 30 days, and čl. 7 st. 4's year remains the limit for a suit filed before the
decision is final. The law's own one-year limitation (Zakon o radu u institucijama BiH čl. 83 st. 5)
against čl. 13 st. 2 is a different pair, across ranks, and stays a candidate (BIH-0045).

Modelling choices. The situation type is a suit by an employee the Pravilnik covers against a decision
on internal transfer of čl. 7 st. 1; days are counted from one origin, a year as 365 days. Conduct:
whether the Court hears the suit on its merits. The time limit of čl. 7 st. 4 is written in what it
allows (a hearing within the year), not in its scope: the scope is every suit against a transfer
decision, as the article says.
-/

namespace BihLaw.Findings.Bih0044

/-- A suit before the Court of BiH against a decision on internal transfer (čl. 7 st. 1). -/
structure Suit where
  /-- The decision is final ('konačne odluke', čl. 13): not appealed in time, or the appeal decided. -/
  final : Bool
  /-- Day the decision was adopted ('dana donošenja odluke'). -/
  adopted : Nat
  /-- Day the decision was delivered ('dana dostave odluke'). -/
  delivered : Nat
  /-- Day the employee received the final decision ('dana prijema konačne odluke'). -/
  finalReceived : Nat
  /-- Day the suit was filed. -/
  filed : Nat
  deriving Repr

def source (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o internom premještaju i raspoređivanju zaposlenika u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 19/12", article }

/-- čl. 7 st. 4: "Zastarjelost podnošenja tužbe pred Sudom Bosne i Hercegovine nastupa u roku jedne
godine od dana dostave odluke." Read with st. 1 ("Interni premještaj i raspoređivanje vrši se na
osnovu odluke koju donosi rukovodilac organa") and st. 3 (suit while an appeal is pending).

Conditions encoded: a suit against a transfer decision (every `Suit`). Allowed: the Court hears it
when it was filed less than a year (365 days) after delivery. -/
def oneYear : Norm Suit Bool :=
  { source := source "čl. 7 st. 4"
    scope := fun _ => True
    deontic := .permission fun s heard => heard = true ∧ s.filed < s.delivered + 365 }

/-- čl. 13 st. 1: "Konačne odluke o premještajima i raspoređivanjima, … mogu se osporiti podnošenjem
tužbe Sudu Bosne i Hercegovine." St. 2: "Tužba se podnosi u roku 30 dana od dana prijema konačne
odluke o premještaju, a ne može se podnijeti nakon isteka roka u trajanju jedne godine od dana
donošenja odluke koja se osporava."

Conditions encoded: a suit against a final transfer decision. Compliant: the Court hears it only if it
was filed within 30 days of receipt of the final decision and within a year of adoption. -/
def thirtyDays : Norm Suit Bool :=
  { source := source "čl. 13 st. 2"
    scope := fun s => s.final = true
    deontic := .duty fun s heard =>
      heard = true → (s.filed ≤ s.finalReceived + 30 ∧ s.filed < s.adopted + 365) }

/-- Witness of the collision: a decision adopted on day 0, delivered on day 9, final on day 24 (no
appeal within 15 days, čl. 7 st. 2); suit on day 92. -/
def witness : Suit :=
  { final := true, adopted := 0, delivered := 9, finalReceived := 24, filed := 92 }

theorem collide : Collide oneYear thirtyDays witness :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
    true, ⟨rfl, by decide⟩, fun h => absurd (h rfl).1 (by decide)⟩

/-- čl. 13 st. 2 is strictly narrower: a suit filed while an appeal against the decision is pending
(not final, čl. 7 st. 3) falls under čl. 7 st. 4 only. -/
theorem more_specific : MoreSpecific thirtyDays oneYear :=
  ⟨fun _ _ => trivial,
    ⟨{ final := false, adopted := 0, delivered := 9, finalReceived := 0, filed := 20 }, trivial,
      fun h => Bool.false_ne_true h⟩⟩

/-- Same act, rank and legal order, čl. 13 st. 2 strictly narrower, no clause on priority: *lex
specialis* settles the collision for čl. 13 st. 2. The rejection of BIH-0044, proved. -/
theorem settled : Settled thirtyDays oneYear :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ∀ s, ¬ GenuineConflictAt oneYear thirtyDays s :=
  fun _ => not_genuine_of_settled (.inr settled)

end BihLaw.Findings.Bih0044
