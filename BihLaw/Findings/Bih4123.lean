import BihLaw.Defeasible

/-!
# BIH-4123: a municipality that keeps no register of its files, Zeničko-dobojski kanton: the 'imalac' of records is fined (Zakon o arhivskoj građi čl. 52 st. 1, 53 st. 1) vs a municipality cannot be liable for a misdemeanour (FBiH Zakon o prekršajima čl. 10)

Formalized in MH-3661, decided like BIH-1512, BIH-2507 and BIH-2588. Zakon o arhivskoj građi ("the Law"): Službene novine Zeničko-dobojskog kantona 4/06 (7. 4. 2006), in force on the eighth day after publication (čl. 57).
FBiH Zakon o prekršajima (ZP): Službene novine Federacije BiH 63/14, in force 14. 8. 2014; 19/25 did not touch čl. 2, 10, 113.

* Law čl. 2: records come from the work of the canton's Assembly, Government and administration, 'općinskog načelnika, općinskih službi za upravu i drugih općinskih
  institucija', and associations and other persons '(u daljem tekstu: stvaraoci, odnosno imaoci registraturne građe)'.
* Law čl. 10 tač. 2: 'Stvaraoci i imaoci registraturne građe: … vode evidenciju o predmetima i aktima'. Čl. 14 tač. 1: they keep archival material in order.
* Law čl. 50: 'Općina s područja Kantona, na svom području, pored poslova iz samoupravnog djelovanja utvrđenih u čl. 10. i 14. ovog zakona: …'
* Law čl. 52 st. 1 tač. 2: 'Novčanom kaznom od 400,00 KM do 4.000,00 KM, kaznit će se za prekršaj imalac registraturne građe ako: … ne vodi evidenciju o predmetima
  i aktima'. Čl. 53 st. 1 tač. 1: 300,00 to 3.000,00 KM, where the holder 'ne sredi, ne čuva i ne održava arhivsku građu u bezbjednom stanju'.
* Law čl. 52 st. 2, 53 st. 2: 'i odgovorno lice imaoca registraturne građe' is fined apart; not affected.
* Law čl. 54: 'drugo pravno lice' is fined apart, for private archival material.
* Law čl. 55: 'Do osnivanja i početka rada Arhiva Kantona, arhivska djelatnost vršit će se u skladu sa Zakonom o arhivskoj građi Federacije Bosne i Hercegovine'.
* ZP čl. 10: 'Za prekršaj ne mogu biti odgovorni Federacija, kanton, grad, općina i mjesne zajednice.' No exception.
* ZP čl. 2 st. 2: liability presupposes a culpable unlawful act or omission; st. 6: 'Prekršaj mogu počiniti fizička i pravna lica.'
* ZP čl. 12 st. 1, čl. 15 st. 1: the ZP covers misdemeanours laid down by cantonal laws.
* ZP čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**Who is fined.** The name 'imaoci' takes in the municipal mayor and services by the definition of čl. 2, and čl. 50 counts the duties of čl. 10 and 14 among the municipality's own. A municipal body is a part of the municipality, which is the legal person (Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine, 49/06, 51/09, čl. 6: 'Jedinica lokalne samouprave ima svojstvo pravnog lica.').
If the fine falls on the municipality, ZP čl. 10 excludes it (`conflict`); if on the body itself, which is no person in law, ZP čl. 2 st. 6 does (`conflict_body_itself`).
A service given legal personality of its own (Zakon o organizaciji organa uprave, 35/05, čl. 54 st. 3) is outside ZP čl. 10 (`no_collision_other`).

**Čl. 55.** No act founding the canton's archive was found. The witness has no working archive, on the reading that čl. 55 speaks of the work of an archive only: čl. 34 st. 1 has
'arhivsku djelatnost' done by the archive, and the duty to keep a register needs none. If čl. 55 also replaced the holders' duties and fines, the FBiH law 45/02 would apply, whose čl. 43 fines only
the responsible person: nothing collides until the archive works (`no_collision_before_archive`), and the conflict is there once it does (`conflict_once_archive_works`).

**The reading not taken.** A penal provision is read strictly, and the Law could mean only those who can be liable under the ZP. Then nothing collides
(`no_collision_if_only_liable`) and the fine keeps its other addressees. Against it: the definition names the municipal bodies, čl. 50 the municipality, and čl. 52 st. 2 fines the responsible person of the same holder 'i' (too).

Conduct: the decision on the misdemeanour. A fine below the lowest amount (ZP čl. 19) and a conditional sentence (čl. 25) count as compliance with the Law;
a reprimand (čl. 27) only under čl. 53, whose fine is at most 3.000 KM. Each presupposes liability.

**Priority.** ZP čl. 113 st. 2 names the law to apply. Across legal orders that shows the cantonal rule to be unlawful and does not settle the pair
(`docs/method/conflicts--fines-and-penalties.md`, "Čl. 113 of the FBiH misdemeanour law"): `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih4123

/-- On whom a fine would fall. -/
inductive Bearer where
  /-- a unit that ZP čl. 10 names -/
  | municipality
  | city
  | canton
  /-- the body itself, taken apart from its unit: no person in law -/
  | bodyItself
  /-- a legal person ZP čl. 10 does not name, such as a public institution or a company -/
  | otherLegalPerson
  deriving Repr, DecidableEq

/-- Named in ZP čl. 10. -/
def Bearer.Exempt (b : Bearer) : Prop := b = .municipality ∨ b = .city ∨ b = .canton

/-- The duties of čl. 10 and 14 used here. -/
inductive Breach where
  /-- no register of files and documents (čl. 10 tač. 2, 52 st. 1 tač. 2) -/
  | register
  /-- archival material not kept in order (čl. 14 tač. 1, 53 st. 1 tač. 1) -/
  | archival
  deriving Repr, DecidableEq

structure Case where
  bearer : Bearer
  /-- the day of the omission, `YYYYMMDD` -/
  day : Nat
  /-- a creator or holder of records in the sense of čl. 2 -/
  holder : Bool
  /-- the duty not fulfilled, if any -/
  breach : Option Breach
  /-- the omission was unlawful and culpable (ZP čl. 2 st. 2, 3) -/
  culpable : Bool
  /-- the canton's archive has been founded and works (čl. 55) -/
  archiveWorks : Bool
  deriving Repr

/-- The decision on the misdemeanour. -/
inductive Decision where
  /-- held liable and fined this amount, in KM -/
  | fined (amount : Nat)
  /-- held liable, the fine determined but suspended (ZP čl. 25) -/
  | conditional
  /-- held liable, a reprimand only (ZP čl. 27) -/
  | reprimand
  | notLiable
  deriving DecidableEq, Repr

/-- Law čl. 52 st. 1 tač. 2, with čl. 2 and 10 (quoted above). Conditions: a holder in the sense of čl. 2 culpably keeps no register of its files, since the Law is in force. Compliant: a fine up to 4.000 KM or a conditional sentence. -/
def fineOwed : Norm Case Decision :=
  { source := { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o arhivskoj građi",
                gazette := "Službene novine Zeničko-dobojskog kantona 4/06", article := "čl. 52 st. 1 tač. 2, čl. 2 st. 1, čl. 10 st. 1 tač. 2" }
    enacted := 20060415
    scope := fun c => 20060415 ≤ c.day ∧ c.holder = true ∧ c.breach = some .register ∧ c.culpable = true
    deontic := .duty fun _ d => (∃ x, d = .fined x ∧ 0 < x ∧ x ≤ 4000) ∨ d = .conditional }

/-- Law čl. 53 st. 1 tač. 1, with čl. 2 and 14 (quoted above): the same for archival material already selected. Compliant: a fine up to 3.000 KM, a conditional sentence or a reprimand. -/
def fineOwed53 : Norm Case Decision :=
  { source := { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o arhivskoj građi",
                gazette := "Službene novine Zeničko-dobojskog kantona 4/06", article := "čl. 53 st. 1 tač. 1, čl. 2 st. 1, čl. 14 st. 1 tač. 1" }
    enacted := 20060415
    scope := fun c => 20060415 ≤ c.day ∧ c.holder = true ∧ c.breach = some .archival ∧ c.culpable = true
    deontic := .duty fun _ d => (∃ x, d = .fined x ∧ 0 < x ∧ x ≤ 3000) ∨ d = .conditional ∨ d = .reprimand }

/-- ZP čl. 10 (quoted above). Conditions: the bearer is one of the units it names; an act since the ZP is in force. Compliant: it is not held liable. -/
def notLiable : Norm Case Decision :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
                gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 10" }
    enacted := 20140814
    scope := fun c => c.bearer.Exempt ∧ 20140814 ≤ c.day
    deontic := .duty fun _ d => d = .notLiable }

/-- ZP čl. 2 st. 6 (quoted above): what is neither a natural nor a legal person commits no misdemeanour. -/
def noPerson : Norm Case Decision :=
  { notLiable with
    source := { notLiable.source with article := "čl. 2 st. 6" }
    scope := fun c => c.bearer = .bodyItself ∧ 20140814 ≤ c.day }

/-- In March 2026, with no cantonal archive at work, a municipal service culpably keeps no register of its files. -/
def witness (b : Bearer) : Case := ⟨b, 20260310, true, some .register, true, false⟩

/-- The witness in words: the municipal service is a holder by čl. 2 and broke čl. 10 tač. 2, so čl. 52 has the holder fined. The legal person is the municipality, which ZP čl. 10 says cannot be liable. -/
theorem conflict : GenuineConflict fineOwed notLiable :=
  ⟨witness .municipality,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, by decide⟩, by
      intro d ⟨h1, h2⟩
      have h2 : d = .notLiable := h2
      subst h2
      rcases h1 with ⟨_, h, _⟩ | h <;> exact Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same for a body of the canton's own administration: the legal person is the canton, which ZP čl. 10 names too. -/
theorem conflict_canton : GenuineConflict fineOwed notLiable :=
  ⟨witness .canton,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inr (Or.inr rfl), by decide⟩, by
      intro d ⟨h1, h2⟩
      have h2 : d = .notLiable := h2
      subst h2
      rcases h1 with ⟨_, h, _⟩ | h <;> exact Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same if the fine is taken to fall on the municipal body itself: ZP čl. 2 st. 6 knows no such offender. -/
theorem conflict_body_itself : GenuineConflict fineOwed noPerson :=
  ⟨witness .bodyItself,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, by
      intro d ⟨h1, h2⟩
      have h2 : d = .notLiable := h2
      subst h2
      rcases h1 with ⟨_, h, _⟩ | h <;> exact Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same for čl. 53 st. 1: a municipality that does not keep its archival material in order. -/
theorem conflict_article_53 : GenuineConflict fineOwed53 notLiable :=
  ⟨⟨.municipality, 20260310, true, some .archival, true, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, by decide⟩, by
      intro d ⟨h1, h2⟩
      have h2 : d = .notLiable := h2
      subst h2
      rcases h1 with ⟨_, h, _⟩ | h | h <;> exact Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- A legal person that ZP čl. 10 does not name can be fined. -/
theorem no_collision_other (c : Case) (h : c.bearer = .otherLegalPerson) : ¬ Collide fineOwed notLiable c := by
  intro ⟨_, h2, _⟩
  have h3 : c.bearer.Exempt := h2.1.1
  rw [h] at h3
  rcases h3 with h3 | h3 | h3 <;> exact Bearer.noConfusion h3

/-- The reading not taken: the Law fines only those who can be liable under the ZP. -/
def fineOwedOnlyLiable : Norm Case Decision :=
  { fineOwed with scope := fun c => fineOwed.scope c ∧ c.bearer = .otherLegalPerson }

theorem no_collision_if_only_liable (c : Case) : ¬ Collide fineOwedOnlyLiable notLiable c ∧ ¬ Collide fineOwedOnlyLiable noPerson c := by
  refine ⟨?_, fun ⟨h1, h2, _⟩ => Bearer.noConfusion (h1.1.2.symm.trans h2.1.1)⟩
  intro ⟨h1, h2, _⟩
  have h3 : c.bearer.Exempt := h2.1.1
  rw [h1.1.2] at h3
  rcases h3 with h3 | h3 | h3 <;> exact Bearer.noConfusion h3

/-- Law čl. 55 read as covering the holders' duties and fines too: until the canton's archive works, the FBiH law 45/02 applies in their place. -/
def article55 : Exception Case :=
  { source := { fineOwed.source with article := "čl. 55" }
    holds := fun c => c.archiveWorks = false }

def fineOwedUnder55 : Norm Case Decision := { fineOwed with exceptions := [article55] }

/-- On that reading nothing collides while the canton has no working archive. -/
theorem no_collision_before_archive (c : Case) (h : c.archiveWorks = false) : ¬ Collide fineOwedUnder55 notLiable c :=
  not_collide_of_defeated_left ⟨article55, List.Mem.head _, h⟩

/-- On that reading too the two laws collide once the archive works. -/
theorem conflict_once_archive_works : GenuineConflict fineOwedUnder55 notLiable :=
  ⟨⟨.municipality, 20260310, true, some .register, true, true⟩,
    ⟨⟨⟨by decide, rfl, rfl, rfl⟩, by
        intro e he ha
        cases he with
        | head => exact Bool.noConfusion ha
        | tail _ h => cases h⟩,
      Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, by decide⟩, by
      intro d ⟨h1, h2⟩
      have h2 : d = .notLiable := h2
      subst h2
      rcases h1 with ⟨_, h, _⟩ | h <;> exact Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih4123
