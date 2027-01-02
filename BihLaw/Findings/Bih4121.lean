import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-4121: fines for a legal person that holds records or archival material from 400, 300 and 250 KM (ZDK Zakon o arhivskoj građi čl. 52–54, st. 1) vs no fine for a legal person below 500 KM (FBiH Zakon o prekršajima čl. 22 st. 4)

Formalized in MH-3660, decided as BIH-1776 (MH-1285) and BIH-2793. This module also holds what BIH-4122 (USK) shares: the situation type, the
federal floor and the general theorems.

**The federal law** ("ZP"): Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014 (19/25 left these articles alone).
* čl. 22 st. 4: 'Novčana kazna za fizičko lice ne može se propisati u iznosu nižem od 30,00 KM, za odgovornu osobu u pravnom licu u iznosu nižem od
  50,00 KM, za pravno lice u iznosu nižem od 500,00 KM, …'
* čl. 19: with mitigating circumstances the penalty may go under the least one laid down for the offence, 'ali ne ispod najmanje zakonske mjere te
  vrste kazne'.
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

Čl. 22 st. 4 is worded for the legislator but meets the power to fine: čl. 113 st. 2 tells whoever applies the laws to apply the ZP, and čl. 19
keeps even a mitigated fine at the least statutory amount (`docs/method/conflicts--fines-and-penalties.md`, "Čl. 113 of the FBiH misdemeanour law").
An inference; the other readings: `conflict_with_mitigation_floor`, `no_conflict_if_no_floor_for_court`.

**The cantonal law**: Zakon o arhivskoj građi, Službene novine Zeničko-dobojskog kantona 4/06 (7. 4. 2006, in force on the eighth day).
* čl. 54 st. 1: 'Novčanom kaznom od 250,00 KM do 2.500,00 KM, kaznit će se za prekršaj drugo pravno lice ako: a. ne prijavi nadležnom arhivu arhivsku
  građu i ne dostavi mu potrebne podatke za evidenciju (član 27. stav 1.) b. ne ponudi Arhivu Kantona arhivsku građu koju namjerava prodati (član 28.
  stav 1.)'. Čl. 27 st. 1 binds 'Stvaraoci, odnosno imaoci arhivske građe u privatnoj svojini'. St. 3 fines a natural person apart.
* čl. 52 st. 1: 'Novčanom kaznom od 400,00 KM do 4.000,00 KM, kaznit će se za prekršaj imalac registraturne građe ako: …' (duties of čl. 10).
* čl. 53 st. 1: 'Novčanom kaznom od 300,00 KM do 3.000,00 KM, kaznit će se za prekršaj imalac registraturne građe ako: …' (duties of čl. 14, 25).
  St. 3 fines a natural person apart; čl. 52 has no such paragraph.
* čl. 2: the holders ('stvaraoci, odnosno imaoci registraturne građe') are the bodies of the canton and the municipalities, 'kao i udruženja građana i
  drugih pravnih i fizičkih lica, koja su organizovana na nivou Kantona i općina'.
* čl. 55: 'Do osnivanja i početka rada Arhiva Kantona, arhivska djelatnost vršit će se u skladu sa Zakonom o arhivskoj građi Federacije Bosne i
  Hercegovine ("Službene novine Federacije Bosne i Hercegovine", broj: 45/02).'

**Čl. 55.** No act founding the canton's archive was found, so the witness has none at work. The proof reads čl. 55 as speaking of the work of an archive only:
čl. 34 st. 1 has 'arhivsku djelatnost' done by the archive, and the duty of a holder to keep a register of its files (čl. 10 tač. 2) needs none. An
inference. If čl. 55 also replaced the holders' duties and fines, the FBiH law 45/02 would apply, whose čl. 44 st. 1 fines a legal person from 3.000
to 10.000 KM: then nothing collides until the archive works (`no_collision_before_archive`, `no_collision_federal_archive_law`), and the conflict is there once it does
(`conflict_once_archive_works`). The duties of čl. 27 and 28 behind čl. 54 are owed to an archive, so that range is taken with one at work
(`conflict_54`).

Modelling choices.
* A holder may be a legal person, a natural person or a body without personality. The federal floor of 500 KM is for legal persons only, so the
  finding is about holders that are legal persons, such as an association of citizens; the other two stay outside (`no_collision_natural`,
  `no_collision_body`). Whether a body of a municipality can be fined at all is BIH-4123.
* `offence` is the article whose st. 1 the offender broke, culpably. Whether a company with private archival material is also an 'imalac' of čl. 2 does
  not matter: all three ranges begin under 500 KM.
* Conduct: the amount of the fine, where one is imposed by the court or by a misdemeanour order. An order may impose only the minimum of a range (ZP
  čl. 54 st. 2). Within a range the court may choose any amount (ZP čl. 22 st. 3), so the cantonal norm is a permission.

**Priority.** Two legal orders: neither the later nor the special law prevails, and no cantonal clause yields. ZP čl. 113 st. 2 is written as
`overrides`, which has effect only within one order; a cantonal law outside the limits stays a finding.
-/

namespace BihLaw.Findings.Bih4121

open BihLaw BihLaw.Patterns

abbrev Fine := Qty .fening

/-- What the offender is in law. -/
inductive Person where
  /-- 'pravno lice' -/
  | legal
  /-- 'fizičko lice' -/
  | natural
  /-- a body or service without legal personality -/
  | body
  deriving Repr, DecidableEq

/-- The role in which a canton's archive law binds the offender. -/
inductive Role where
  /-- 'imalac registraturne građe' (ZDK čl. 2); 'stvaralac javne arhivske i registraturne građe' (USK čl. 5 st. 1) -/
  | holder
  /-- whoever has archival material in private ownership (ZDK čl. 27) -/
  | privateHolder
  /-- the canton's archive (USK čl. 39) -/
  | archive
  /-- its director (USK čl. 42) -/
  | director
  deriving Repr, DecidableEq

/-- An offender on whom a fine is imposed. -/
structure Case where
  person : Person
  role : Role
  /-- The offence committed: in ZDK the article (52, 53, 54), in USK the item of čl. 48 st. 2 (1 to 6). -/
  offence : Nat
  /-- No graver consequences and mitigating circumstances (ZP čl. 19). -/
  mitigated : Bool
  /-- The archive to which the duties are owed has been founded and works (ZDK čl. 55). -/
  archiveWorks : Bool
  deriving Repr

/-! ## The federal floor -/

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := article }

/-- ZP čl. 113 st. 2: the ZP applies where other laws in the Federation are contrary to it. -/
def clause (src : Source) : Prop :=
  src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧ src.act ≠ "Zakon o prekršajima"

/-- ZP čl. 22 st. 4 with čl. 19 and čl. 113 st. 2 (quoted above). Condition: a legal person. Compliant: a fine of at least 500 KM. -/
def floor : Norm Case Fine :=
  { source := federalSource "čl. 22 st. 4"
    enacted := 20140814
    scope := fun c => c.person = .legal
    overrides := clause
    deontic := .duty fun _ f => km 500 ≤ f }

/-- ZP čl. 19 alone, which addresses the court: a mitigated fine is not under the least statutory one, for a legal person 500 KM. -/
def mitigationFloor : Norm Case Fine :=
  { floor with
    source := federalSource "čl. 19"
    scope := fun c => c.person = .legal ∧ c.mitigated = true }

/-- The floor if neither čl. 22 st. 4 nor čl. 19 with it bound whoever imposes the fine (`reaches` false). -/
def floorIf (reaches : Bool) : Norm Case Fine :=
  { floor with scope := fun c => c.person = .legal ∧ reaches = true }

/-- The reading not taken: čl. 22 st. 4, and čl. 19 with it, speak to the legislator only. Then nothing collides. -/
theorem no_conflict_if_no_floor_for_court (n : Norm Case Fine) : ¬ GenuineConflict n (floorIf false) :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.2.1.1.2

/-- Control: the floor of 500 KM does not reach a natural person. -/
theorem no_collision_natural (n : Norm Case Fine) (c : Case) (h : c.person = .natural) : ¬ Collide n floor c :=
  fun ⟨_, h2, _⟩ => Person.noConfusion (h.symm.trans h2.1)

/-- Control: nor a body without legal personality. -/
theorem no_collision_body (n : Norm Case Fine) (c : Case) (h : c.person = .body) : ¬ Collide n floor c :=
  fun ⟨_, h2, _⟩ => Person.noConfusion (h.symm.trans h2.1)

/-! ## The shape of a cantonal range -/

/-- 'Novčanom kaznom od `lo` do `hi` KM kaznit će se za prekršaj …' under the conditions `who`. Allowed: any amount of the range. -/
def fineRange (src : Source) (inForce : Nat) (who : Case → Prop) (lo hi : Nat) : Norm Case Fine :=
  { source := src
    enacted := inForce
    scope := who
    deontic := .permission fun _ f => km lo ≤ f ∧ f ≤ km hi }

theorem km_le {a b : Nat} (h : a ≤ b) : km a ≤ km b := by
  show a * 100 + 0 ≤ b * 100 + 0
  omega

theorem km_not_le {a b : Nat} (h : b < a) : ¬ km a ≤ km b := by
  show ¬ (a * 100 + 0 ≤ b * 100 + 0)
  omega

/-- A cantonal range that begins under 500 KM collides, at its minimum, with the federal floor in every case of a legal person it covers. -/
theorem genuine_of_minimum {src : Source} {inForce : Nat} {who : Case → Prop} {lo hi : Nat} (canton : String)
    (hj : src.jurisdiction = .canton canton) (c : Case) (hp : c.person = .legal) (hw : who c) (hr : lo ≤ hi) (hlo : lo < 500) :
    GenuineConflictAt (fineRange src inForce who lo hi) floor c :=
  ⟨⟨Norm.applies_of_no_exceptions rfl hw, Norm.applies_of_no_exceptions rfl hp, km lo, ⟨km_le (Nat.le_refl lo), km_le hr⟩, km_not_le hlo⟩,
    unsettled_of_order_ne (by show src.jurisdiction ≠ .fbih; rw [hj]; exact Jurisdiction.noConfusion) id id⟩

/-- The same against čl. 19 alone, for a mitigated case. -/
theorem genuine_of_minimum_mitigated {src : Source} {inForce : Nat} {who : Case → Prop} {lo hi : Nat} (canton : String)
    (hj : src.jurisdiction = .canton canton) (c : Case) (hp : c.person = .legal) (hm : c.mitigated = true) (hw : who c)
    (hr : lo ≤ hi) (hlo : lo < 500) :
    GenuineConflictAt (fineRange src inForce who lo hi) mitigationFloor c :=
  ⟨⟨Norm.applies_of_no_exceptions rfl hw, Norm.applies_of_no_exceptions rfl ⟨hp, hm⟩, km lo,
      ⟨km_le (Nat.le_refl lo), km_le hr⟩, km_not_le hlo⟩,
    unsettled_of_order_ne (by show src.jurisdiction ≠ .fbih; rw [hj]; exact Jurisdiction.noConfusion) id id⟩

/-! ## Zeničko-dobojski kanton -/

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o arhivskoj građi",
    gazette := "Službene novine Zeničko-dobojskog kantona 4/06", article := article }

/-- Čl. 54 st. 1 (quoted above). Conditions: a legal person with archival material in private ownership that broke čl. 27 st. 1 or 28 st. 1, owed
to an archive at work. Allowed: 250 to 2.500 KM. -/
def cl54 : Norm Case Fine :=
  fineRange (cantonalSource "čl. 54 st. 1") 20060415 (fun c => c.person = .legal ∧ c.role = .privateHolder ∧ c.archiveWorks = true ∧ c.offence = 54) 250 2500

/-- Čl. 52 st. 1 (quoted above). Conditions: a holder of records, whatever it is in law, that broke a duty of čl. 10. Allowed: 400 to 4.000 KM. -/
def cl52 : Norm Case Fine :=
  fineRange (cantonalSource "čl. 52 st. 1") 20060415 (fun c => c.role = .holder ∧ c.offence = 52) 400 4000

/-- Čl. 53 st. 1 (quoted above). Conditions: a holder of records other than a natural person (st. 3) that broke a duty of čl. 14 or 25. Allowed: 300 to
3.000 KM. -/
def cl53 : Norm Case Fine :=
  fineRange (cantonalSource "čl. 53 st. 1") 20060415 (fun c => c.role = .holder ∧ c.person ≠ .natural ∧ c.offence = 53) 300 3000

/-- A company that did not report its private archival material to the archive at work. -/
def company : Case := { person := .legal, role := .privateHolder, offence := 54, mitigated := false, archiveWorks := true }

/-- An association of citizens, a holder under čl. 2, that broke a duty sanctioned by the article, with no cantonal archive at work. -/
def association (art : Nat) : Case := { person := .legal, role := .holder, offence := art, mitigated := false, archiveWorks := false }

/-- The witness in words: an association of citizens keeps no register of its files (čl. 10 tač. 2) and is fined 400 KM. ZDK čl. 52 st. 1 allows that
amount; under ZP čl. 22 st. 4 a legal person's fine is at least 500 KM. -/
theorem conflict : GenuineConflict cl52 floor :=
  ⟨association 52, genuine_of_minimum "Zeničko-dobojski" rfl (association 52) rfl ⟨rfl, rfl⟩ (by decide) (by decide)⟩

/-- An association of citizens does not keep its archival material safe (čl. 14 tač. 1) and is fined 300 KM under čl. 53. -/
theorem conflict_53 : GenuineConflict cl53 floor :=
  ⟨association 53, genuine_of_minimum "Zeničko-dobojski" rfl (association 53) rfl ⟨rfl, fun h => Person.noConfusion h, rfl⟩
    (by decide) (by decide)⟩

/-- Where an archive works, a company does not report its archival material to it (čl. 27 st. 1) and is fined 250 KM under čl. 54. -/
theorem conflict_54 : GenuineConflict cl54 floor :=
  ⟨company, genuine_of_minimum "Zeničko-dobojski" rfl company rfl ⟨rfl, rfl, rfl, rfl⟩ (by decide) (by decide)⟩

/-- If čl. 22 st. 4 bound the legislator only, čl. 19 would still bind the court where there are mitigating circumstances. -/
theorem conflict_with_mitigation_floor : GenuineConflict cl52 mitigationFloor :=
  ⟨{ association 52 with mitigated := true },
    genuine_of_minimum_mitigated "Zeničko-dobojski" rfl { association 52 with mitigated := true } rfl rfl ⟨rfl, rfl⟩ (by decide) (by decide)⟩

/-! ### Čl. 55 read as covering the holders' duties and fines too -/

/-- Čl. 55 (quoted above) on that reading: until the canton's archive works, the FBiH law 45/02 applies in place of the canton's range. -/
def article55 : Exception Case :=
  { source := cantonalSource "čl. 55", holds := fun c => c.archiveWorks = false }

def cl52Under55 : Norm Case Fine := { cl52 with exceptions := [article55] }

/-- On that reading nothing collides while the canton has no working archive. -/
theorem no_collision_before_archive (c : Case) (h : c.archiveWorks = false) : ¬ Collide cl52Under55 floor c :=
  not_collide_of_defeated_left ⟨article55, List.Mem.head _, h⟩

/-- On that reading too the two laws collide once the archive works. -/
theorem conflict_once_archive_works : GenuineConflict cl52Under55 floor :=
  ⟨{ association 52 with archiveWorks := true },
    ⟨⟨⟨rfl, rfl⟩, by
        intro e he ha
        cases he with
        | head => exact Bool.noConfusion ha
        | tail _ h => cases h⟩,
      Norm.applies_of_no_exceptions rfl rfl, km 400, ⟨km_le (by decide), km_le (by decide)⟩, km_not_le (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- FBiH Zakon o arhivskoj građi, 45/02, čl. 44 st. 1: 'Za radnje iz člana 43. ovog zakona, kaznit će se za prekršaj pravna osoba - stvaralac i imalac
registraturne i arhivske građe novčanom kaznom od 3.000 KM do 10.000 KM.' -/
def federalArchiveLaw : Norm Case Fine :=
  fineRange { jurisdiction := .fbih, rank := .law, act := "Zakon o arhivskoj građi Federacije Bosne i Hercegovine",
              gazette := "Službene novine Federacije BiH 45/02", article := "čl. 44 st. 1" }
    0 (fun c => c.person = .legal ∧ c.role = .holder) 3000 10000

/-- The range that would then apply lies above the floor. -/
theorem no_collision_federal_archive_law (c : Case) : ¬ Collide federalArchiveLaw floor c := by
  intro ⟨_, _, f, ⟨h1, _⟩, h3⟩
  apply h3
  have h1 : 3000 * 100 + 0 ≤ f.val := h1
  show 500 * 100 + 0 ≤ f.val
  omega

/-- A fine of 500 KM honours both laws in all three articles: the conflict is about the amounts below. -/
theorem shared_amount : (km 250 ≤ km 500 ∧ km 500 ≤ km 2500) ∧ (km 400 ≤ km 500 ∧ km 500 ≤ km 4000) ∧
    (km 300 ≤ km 500 ∧ km 500 ≤ km 3000) :=
  ⟨⟨km_le (by decide), km_le (by decide)⟩, ⟨km_le (by decide), km_le (by decide)⟩, ⟨km_le (by decide), km_le (by decide)⟩⟩

end BihLaw.Findings.Bih4121
