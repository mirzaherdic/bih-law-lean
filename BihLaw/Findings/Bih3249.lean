import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-3249: the Srednjobosanski kanton police agreement applied again from 1 August 2026 by a late extension vs at most 90 days after its term (FBiH Zakon o radu čl. 140 st. 3, 4)

Formalized in MH-2701. Related: BIH-1547, BIH-2414 (the same 90 days, clauses of the agreement itself).

Kolektivni ugovor za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 7/25; "KU"):
* čl. 74 st. 1: 'Ovaj ugovor se zaključuje na period od 1 (jedne) godine.' St. 2: 'Ukoliko se ovaj Ugovor ne produži do njegovog isteka, primjenjivat će se još 90 dana.'
* čl. 80: 'primjenjivat će se od 01. 05. 2025.godine'.

Sporazum o produženju važenja Kolektivnog ugovora … (Službene novine Srednjobosanskog kantona 8/26, signed 14. 7. 2026, published 27. 7. 2026; "SP"):
* čl. 1: 'Na osnovu ovog Sporazuma produžava se važenje Kolektivnog ugovora … na period od 1. augusta 2026. godine do 31. jula 2026. godine.' The Croatian
  edition of the same issue has 2027 as the last year; the Bosnian one, printed so, ends before it begins and is read as a misprint.

FBiH Zakon o radu (Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24; "ZOR"), čl. 140:
* st. 2: 'Kolektivni ugovor može se zaključiti na određeno vrijeme, koje ne može biti duže od tri godine.'
* st. 3: 'Kolektivni ugovor prestaje da važi istekom roka iz stava 2. ovog član, a primjenjivaće se najduže 90 dana nakon isteka roka na koji je zaključen.'
* st. 4: 'Kolektivni ugovor iz stava 2. ovog člana može se produžiti sporazumom strana koje su ga zaključile najkasnije 30 dana prije isteka važenja tog ugovora.'

ZOR applies to the canton's police officers (police officials law čl. 97), whose law has no rule of its own on how long an agreement lasts.

**Is SP a new agreement?** The parties may conclude a new one at any time (st. 2), also with the old text. SP calls itself an extension of the old one's
validity, and st. 4 would say little if a late extension counted as a new agreement; but no text excludes that a court sees one in it. So this is an open term, an exception
of st. 3, and `conflict` takes as a hypothesis that it is not met.

**St. 4 is read as a condition of the extension**, not as a mere rule of order: after the term nothing is left in force that could be prolonged (st. 3), and
KU čl. 74 st. 2 itself speaks of an extension 'do njegovog isteka'. The other reading is a control.
-/

namespace BihLaw.Findings.Bih3249

open BihLaw

set_option maxRecDepth 8000

/-- A day of a police officer's work, for which a right that only KU gives is claimed. -/
structure WorkDay where
  /-- the day of the work -/
  work : Date
  /-- the day the parties agreed on the extension -/
  extensionAgreed : Date
  deriving Repr

/-- KU čl. 74 st. 1 with čl. 80: one year from 1 May 2025, so the last day is 30 April 2026. -/
def termEnd : Date := { year := 2026, month := 4, day := 30 }

def spFrom : Date := { year := 2026, month := 8, day := 1 }
/-- 'do 31. srpnja 2027.' (Croatian edition). -/
def spTo : Date := { year := 2027, month := 7, day := 31 }
/-- The day SP was signed. -/
def spSigned : Date := { year := 2026, month := 7, day := 14 }

def spSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
    act := "Sporazum o produženju važenja Kolektivnog ugovora za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 8/26", article }

def zorSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Whether SP, by its content, is a new collective agreement with the old text (ZOR čl. 140 st. 2). -/
def newAgreement : OpenTerm WorkDay :=
  { term := "produžava se važenje Kolektivnog ugovora"
    source := spSource "čl. 1"
    decidedBy := "the competent court in a dispute on the application of the agreement (KU čl. 77, ZOR čl. 149)"
    why := "the act calls itself an extension, but the parties may conclude a new agreement at any time and no text says whether an extension agreed too late counts as one" }

/-- SP čl. 1 (quoted above).

Condition: the work falls in the period of the extension. Compliant: the ministry applies KU to it. -/
def extensionOrders : Norm WorkDay Bool :=
  { source := spSource "čl. 1"
    enacted := 20260714
    scope := fun d => spFrom ≤ d.work ∧ d.work ≤ spTo
    deontic := .duty fun _ applied => applied = true }

/-- ZOR čl. 140 st. 3 (quoted above), for an agreement whose term ends on `e`.

Condition: more than 90 days since the end of the term. Exceptions: st. 4, an extension agreed at least 30 days before that end; st. 2, a new agreement.
Compliant: KU is not applied. -/
def lawEnds (e : Date) : Norm WorkDay Bool :=
  { source := zorSource "čl. 140 st. 3"
    scope := fun d => e.addDays 90 < d.work
    exceptions :=
      [{ source := zorSource "čl. 140 st. 4", holds := fun d => d.extensionAgreed.addDays 30 ≤ e },
       { source := zorSource "čl. 140 st. 2", holds := fun d => newAgreement.Holds d }]
    deontic := .duty fun _ applied => applied = false }

/-- The 90th day after 30 April 2026 is 29 July 2026: SP starts after it. -/
theorem day90 : termEnd.addDays 90 = { year := 2026, month := 7, day := 29 } := by decide

/-- An extension could be agreed up to 31 March 2026. -/
theorem last_day_to_extend : ({ year := 2026, month := 3, day := 31 } : Date).addDays 30 = termEnd := by decide

/-- Work on 15 September 2026; the extension agreed on 14 July 2026. -/
def witness : WorkDay := { work := { year := 2026, month := 9, day := 15 }, extensionAgreed := spSigned }

theorem collide_of {e : Date} {d : WorkDay} (hs : extensionOrders.scope d) (h90 : e.addDays 90 < d.work)
    (hlate : ¬ d.extensionAgreed.addDays 30 ≤ e) (hnew : ¬ newAgreement.Holds d) :
    Collide extensionOrders (lawEnds e) d := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, ⟨h90, fun x hx => ?_⟩, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩
  rcases List.mem_cons.1 hx with h | h
  · subst h; exact hlate
  · cases List.mem_singleton.1 h; exact hnew

theorem unsettled (e : Date) : ¬ Settled extensionOrders (lawEnds e) ∧ ¬ Settled (lawEnds e) extensionOrders :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- An officer works on 15 September 2026 and claims a right only KU gives. SP čl. 1 orders KU applied from 1 August 2026. The term ended on 30 April 2026,
the 90 days of ZOR čl. 140 st. 3 on 29 July, and the extension was agreed on 14 July, not by 31 March (st. 4). If SP is not a new agreement, no conduct
honours both, and no reconciling rule orders the two. -/
theorem conflict (h : ¬ newAgreement.Holds witness) : GenuineConflict extensionOrders (lawEnds termEnd) :=
  ⟨witness, collide_of (by constructor <;> decide) (by decide) (by decide) h, unsettled _⟩

/-- Control: the same if the year is counted from the signature (14 May 2025) or from the publication (30 May 2025). -/
theorem conflict_if_term_from_signature (h : ¬ newAgreement.Holds witness) :
    GenuineConflict extensionOrders (lawEnds { year := 2026, month := 5, day := 14 }) :=
  ⟨witness, collide_of (by constructor <;> decide) (by decide) (by decide) h, unsettled _⟩

theorem conflict_if_term_from_publication (h : ¬ newAgreement.Holds witness) :
    GenuineConflict extensionOrders (lawEnds { year := 2026, month := 5, day := 30 }) :=
  ⟨witness, collide_of (by constructor <;> decide) (by decide) (by decide) h, unsettled _⟩

/-- Control: if SP is a new agreement, nothing collides. -/
theorem no_collision_if_new_agreement (e : Date) (d : WorkDay) (h : newAgreement.Holds d) : ¬ Collide extensionOrders (lawEnds e) d :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_singleton.2 rfl), h⟩

/-- Control: an extension agreed in time removes the collision. -/
theorem no_collision_if_agreed_in_time (e : Date) (d : WorkDay) (h : d.extensionAgreed.addDays 30 ≤ e) :
    ¬ Collide extensionOrders (lawEnds e) d :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- ZOR čl. 140 st. 3 where st. 4 is a mere rule of order: any extension the parties agreed on, also a late one, is an exception. -/
def lawEndsUnlessExtended (e : Date) : Norm WorkDay Bool :=
  { lawEnds e with exceptions := [{ source := zorSource "čl. 140 st. 4", holds := fun d => d.extensionAgreed ≤ d.work }] }

/-- Control: on that reading, not taken, the late extension stands and nothing collides in the witness. -/
theorem no_collision_if_rule_of_order (e : Date) : ¬ Collide extensionOrders (lawEndsUnlessExtended e) witness :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, show spSigned ≤ witness.work by decide⟩

/-- Control: the period as the Bosnian edition prints it, to 31 July 2026, holds no day at all; the conflict rests on the Croatian edition's 2027. -/
theorem printed_period_empty (d : Date) : ¬ (spFrom ≤ d ∧ d ≤ { year := 2026, month := 7, day := 31 }) := fun ⟨h1, h2⟩ =>
  absurd (Nat.le_trans h1 h2) (by decide)

end BihLaw.Findings.Bih3249
