import BihLaw.Findings.Bih1896

/-!
# BIH-1897: new travel document for a refugee after a seizure: a right of every refugee (state Zakon o azilu čl. 78 st. 2), a ban being a protective measure of at most two years (travel documents law čl. 25a st. 2) vs any seizure bans a new document (rulebook 65/16 čl. 13 st. 7)

Formalized in MH-1391. The right, its exceptions, their quotes and the two readings of asylum law čl. 75: `Bih1896.lean`. The same clash for citizens, under the instruction
55/09: BIH-1878 (MH-1382), read in the same way.

* Rulebook (65/16) čl. 13 st. 7: 'Oduzimanje putne isprave predstavlja zabranu za izdavanje nove putne isprave istoj osobi.' Čl. 12 st. 1: grounds of seizure, among them
  'b) ako drugom licu dozvoli korištenje svoje putne isprave;'.
* ZPI čl. 25a st. 2: for the misdemeanours of its st. 1, 'zaštitna mjera zabrane izdavanja putne isprave do dvije godine'. Lending one's document is a misdemeanour of
  čl. 25b, for which no such measure is provided. Čl. 21 does not name an earlier seizure as a ground of refusal, nor does čl. 7 of the rulebook.

**The readings.**
* The ban has no ground and no end. The rulebook on stateless persons, of the same day and the same ministry, ends its ban ('dok ne prestanu razlozi oduzimanja iste',
  čl. 13 st. 8); this one does not have the words. St. 10 returns only a *temporarily* seized document. Read as lasting only while the reason for the seizure does, the ban
  would not reach the witness (`apart_if_ban_ends_with_reason`).
* A ban while the seized document is still valid can be explained by one document for one person, so the right is encoded only for a person without a valid one.
-/

namespace BihLaw.Findings.Bih1897

open BihLaw BihLaw.Findings.Bih1896

/-- Rulebook čl. 13 st. 7 (quoted above). Condition: a travel document of the same person was seized, on any ground. Compliant: no new one is issued. -/
def ban : Norm Application Decision :=
  { source := rulebook "čl. 13 st. 7"
    enacted := 20160910
    scope := fun a => a.seized = true
    deontic := .duty fun _ d => d ≠ .issue }

def witness : Application :=
  { refugee := true, complete := true, hasValidOne := false, refusalGround := false, protectiveBan := false, statusProceedings := false,
    seized := true, reasonPersists := false }

/-- Every application the law covers collides once an earlier document was seized. -/
theorem collide (r : Reading) (a : Application) (hr : (lawful r).applies a) (hs : a.seized = true) : Collide (lawful r) ban a :=
  ⟨hr, Norm.applies_of_no_exceptions rfl hs, .issue, rfl, fun h => h rfl⟩

/-- The witness in words: a refugee once let another person use their travel document, and it was seized (čl. 12 st. 1 tač. b). Its two years have since run out. Still a
refugee, they file a complete application for a new one; no ground of refusal exists and no court has imposed a ban. The law gives them the document; the rulebook forbids
issuing it, without end. -/
theorem conflict (r : Reading) : GenuineConflict (lawful r) ban :=
  ⟨witness, collide r witness ⟨⟨rfl, rfl, rfl⟩, by simp [lawful, grounds, protectiveMeasure, witness]⟩ rfl, unsettled r _ rfl (fun _ h => h)⟩

/-- Control: where the law itself refuses or bans the document, nothing collides. -/
theorem apart_where_law_refuses (r : Reading) (a : Application) (h : a.refusalGround = true ∨ a.protectiveBan = true) : ¬ Collide (lawful r) ban a := by
  apply not_collide_of_defeated_left
  rcases h with h | h
  · exact ⟨grounds, by simp [lawful], h⟩
  · exact ⟨protectiveMeasure, by simp [lawful], h⟩

/-- The reading **not** taken: the ban lasts only while the reason for the seizure does. -/
def banWhileReasonLasts : Norm Application Decision := { ban with scope := fun a => a.seized = true ∧ a.reasonPersists = true }

theorem apart_if_ban_ends_with_reason (r : Reading) (a : Application) (h : a.reasonPersists = false) : ¬ Collide (lawful r) banWhileReasonLasts a :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2)

end BihLaw.Findings.Bih1897
