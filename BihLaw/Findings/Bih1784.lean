import BihLaw.Defeasible

/-!
# BIH-1784 (rejected): the order becomes final on the day of the missed hearing (FBiH Zakon o prekršajima čl. 66 tač. 1 with čl. 55 st. 6) vs eight days from delivery to ask for a court decision (čl. 55 st. 1 tač. 12, čl. 58 st. 1)

Zakon o prekršajima (Službene novine Federacije BiH 63/14, 19/25). Examined in MH-1286.

* čl. 55 st. 1 tač. 12: the order contains "uputstvo da se novčana kazna, šteta i troškovi trebaju platiti, ili da okrivljeni mora zatražiti sudsko
  odlučivanje o prekršajnom nalogu u roku osam dana od dana uručenja;"
* čl. 55 st. 6: "Ako postoji dogovor između ovlaštenog organa i suda prekršajnim nalogom može se odrediti datum i vrijeme usmenog pretresa koji ne
  može biti kraći od osam dana od datuma izdavanja prekršajnog naloga."
* čl. 58 st. 1: "Ako je prekršajni nalog pravilno dostavljen … i ako okrivljeni u roku koji je određen u prekršajnom nalogu ne prihvati odgovornost
  …, ili ne zatraži odlučivanje o predmetu pred sudom, smatrat će se da je okrivljeni prihvatio odgovornost propuštanjem i prekršajni nalog će
  postati konačan i izvršan."
* čl. 59 st. 1: "Okrivljeni koji primi prekršajni nalog i želi se o predmetu odlučiti pred sudom mora: 1) zatražiti sudsko odlučivanje … prije
  isteka roka određenog prekršajnim nalogom i 2) pojaviti se pred sudom na dan i u vrijeme određeno za usmeni pretres po prekršajnom nalogu, …"
* čl. 66: "Okrivljeni koji se ne pojavi na dan i u vrijeme određeno za usmeni pretres u skladu sa članom 55. stav (6) ili članom 65. stav (3) ovog
  zakona smatrat će se da je prihvatio odgovornost propuštanjem da se pojavi, ako je: 1) prekršajni postupak pokrenut putem prekršajnog naloga,
  prekršajni nalog postat će konačan i izvršan s danom kada je usmeni pretres trebao biti održan u skladu sa članom 58. ovog zakona, …"

**The collision.** The hearing is counted from issue, the request from delivery, so an order delivered late can set a hearing that falls before
the eighth day (`collide`).

**Why it is no defect.** The eight days hold for every order that is delivered. Čl. 66 tač. 1 governs only those for which a hearing was set and
at which the accused did not appear: it is strictly narrower, in the same law, and prevails (`settled`). Čl. 59 st. 1 says the same: who wants
the court to decide must ask in time **and** appear on the day the order sets. An accused who learns of a hearing within the eight days must
come to it; one who had good reasons, or was not served, has restitution (čl. 93).

**The other readings.** Čl. 66 may cover only an accused who has already asked for the court's decision (without a request there is nothing to
hear), or, by its words 'u skladu sa članom 58.', only one whose time to ask has run out. Each adds a condition to čl. 66, and the result
is the same whatever the condition is (`not_genuine_on_any_reading`); on the second nothing collides at all (`no_collision_if_time_must_end`).
-/

namespace BihLaw.Findings.Bih1784

open BihLaw

/-- A misdemeanour order and what followed; days are counted from any fixed day. -/
structure Case where
  issued : Nat
  /-- the day it was properly delivered (čl. 56, čl. 58 st. 1), if it was -/
  delivered : Option Nat
  /-- the day of the hearing the order set (čl. 55 st. 6) -/
  hearingInOrder : Option Nat
  /-- the day of the hearing the court set after a request (čl. 65 st. 3) -/
  hearingByCourt : Option Nat
  /-- the accused appeared at the hearing -/
  appeared : Bool
  deriving Repr

/-- A hearing on day `h`, set in accordance with čl. 55 st. 6 (at least eight days from issue) or čl. 65 st. 3. -/
def Hearing (s : Case) (h : Nat) : Prop :=
  (s.hearingInOrder = some h ∧ s.issued + 8 ≤ h) ∨ s.hearingByCourt = some h

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- čl. 55 st. 1 tač. 12 with čl. 58 st. 1 (quoted above). Condition: the order was properly delivered. Conduct: the day of a request the court
takes up. Allowed: any day up to the eighth after delivery. -/
def mayAsk : Norm Case Nat :=
  { source := src "čl. 55 st. 1 tač. 12, čl. 58 st. 1"
    enacted := 20140814
    scope := fun s => ∃ d, s.delivered = some d
    deontic := .permission fun s c => ∃ d, s.delivered = some d ∧ d ≤ c ∧ c ≤ d + 8 }

/-- čl. 66 tač. 1 (quoted above). Conditions encoded: the proceedings were started by an order (the situation type), which was properly delivered
('u skladu sa članom 58.'), a hearing was set, the accused did not appear; and `P`, whatever more a reading asks. Compliant: the order is
final from the day of the hearing, so no request made on that day or later is taken up. -/
def finalOnHearing (P : Case → Prop) : Norm Case Nat :=
  { source := src "čl. 66 tač. 1"
    enacted := 20140814
    scope := fun s => (∃ d, s.delivered = some d) ∧ (∃ h, Hearing s h) ∧ s.appeared = false ∧ P s
    deontic := .duty fun s c => ∀ h, Hearing s h → c < h }

/-- Issued on day 0 with a hearing on day 9, delivered on day 5; the accused does not appear. -/
def lateDelivery : Case :=
  { issued := 0, delivered := some 5, hearingInOrder := some 9, hearingByCourt := none, appeared := false }

/-- The two do collide: a request on day 11 is within eight days of delivery and after the hearing. -/
theorem collide : Collide mayAsk (finalOnHearing fun _ => True) lateDelivery :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨5, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨5, rfl⟩, ⟨9, Or.inl ⟨rfl, by decide⟩⟩, rfl, trivial⟩,
    11, ⟨5, rfl, by decide, by decide⟩, fun h => absurd (h 9 (Or.inl ⟨rfl, by decide⟩)) (by decide)⟩

/-- Čl. 66 tač. 1 is strictly narrower: an accused who appeared is under the general rule only. -/
theorem more_specific (P : Case → Prop) : MoreSpecific (finalOnHearing P) mayAsk :=
  ⟨fun _ h => h.1, { lateDelivery with appeared := true }, ⟨5, rfl⟩, fun h => Bool.noConfusion h.2.2.1⟩

/-- *Lex specialis* within the act. -/
theorem settled (P : Case → Prop) : Settled (finalOnHearing P) mayAsk :=
  settled_specialis_within_act rfl rfl rfl (more_specific P) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection on any reading of čl. 66 that asks for more. -/
theorem not_genuine_on_any_reading (P : Case → Prop) : ¬ GenuineConflict mayAsk (finalOnHearing P) :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr (settled P)) h

/-- The rejection, čl. 66 read as written. -/
theorem not_genuine : ¬ GenuineConflict mayAsk (finalOnHearing fun _ => True) :=
  not_genuine_on_any_reading _

/-- If čl. 66 reaches only an accused whose eight days ended before the hearing, nothing collides. -/
theorem no_collision_if_time_must_end (s : Case) :
    ¬ Collide mayAsk (finalOnHearing fun s => ∀ d h, s.delivered = some d → Hearing s h → d + 8 < h) s := by
  intro ⟨_, hb, c, ⟨d, hd, _, hc⟩, hno⟩
  exact hno fun h hh => Nat.lt_of_le_of_lt hc (hb.1.2.2.2 d h hd hh)

end BihLaw.Findings.Bih1784
