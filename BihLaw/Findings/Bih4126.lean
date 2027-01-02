import BihLaw.Defeasible

/-!
# BIH-4126: a municipality that does not keep its records in order, Zapadnohercegovački kanton: the 'imatelj i stvaratelj' is fined 1.500 to 5.000 KM (Zakon o arhivskoj djelatnosti čl. 44 st. 1) vs a municipality cannot be liable for a misdemeanour (FBiH Zakon o prekršajima čl. 10)

Formalized in MH-3661, decided like BIH-1512, BIH-2507 and BIH-2588. Zakon o arhivskoj djelatnosti ("the Law"): Narodne novine Županije Zapadnohercegovačke 14/26, in force 18. 6. 2026 (čl. 54).
FBiH Zakon o prekršajima (ZP): Službene novine Federacije BiH 63/14, in force 14. 8. 2014; 19/25 did not touch čl. 2, 10, 113.

* Law čl. 2 tač. j: 'stvaratelj arhivske i registraturske građe je pravna ili fizička osoba čijim djelovanjem ona nastaje'; tač. k: the holder is its owner or possessor or whoever
  manages or keeps it.
* Law čl. 2 tač. h: public records come from the work of 'tijela vlasti i drugih institucija, tijela jedinica lokalne samouprave, ustanova i javnih poduzeća, …
  (u daljnjem tekstu: stvaratelji javne arhivske i registraturske građe)'.
* Law čl. 10 st. 2 tač. a: 'Stvaratelji i imatelji arhivske i registraturske građe: a) vode evidenciju, sređuju i čuvaju građu u skladu sa ovim Zakonom i svojim općim aktom'.
* Law čl. 44 st. 1 tač. b: 'Novčanom kaznom od 1.500,00 do 5.000,00 KM kaznit će se za prekršaj imatelj i stvaratelj ako: … ne vodi evidenciju, ne sređuje, ne čuva i ne
  održava arhivsku i registratursku građu u osiguranom stanju'.
* Law čl. 44 st. 2: 'i odgovorna osoba stvaratelj i imatelj građe' (as printed) is fined apart; not affected. Čl. 45 st. 1: 'druga pravna osoba', for private archival material.
* ZP čl. 10: 'Za prekršaj ne mogu biti odgovorni Federacija, kanton, grad, općina i mjesne zajednice.' No exception.
* ZP čl. 2 st. 2: liability presupposes a culpable unlawful act or omission; st. 6: 'Prekršaj mogu počiniti fizička i pravna lica.'
* ZP čl. 12 st. 1, čl. 15 st. 1: the ZP covers misdemeanours laid down by cantonal laws.
* ZP čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**Who is fined.** Čl. 2 tač. h names the bodies of the units of local self-government as creators of public records. The creator is by definition a legal or natural person, so the fine cannot fall on the municipal body itself, unlike in BIH-4123 and BIH-4124: the legal person whose work creates
the records of a municipal service is the municipality (Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine, 49/06, 51/09, čl. 6: 'Jedinica lokalne samouprave ima svojstvo pravnog lica.').

**The reading not taken.** A penal provision is read strictly, and the Law could mean only those who can be liable under the ZP. Then nothing collides
(`no_collision_if_only_liable`) and the fine keeps its other addressees. Against it: the definition of tač. h names the
municipal bodies, which that of Kanton Sarajevo (BIH-4125) does only through its čl. 14, čl. 44 st. 2 fines the responsible person of the same creator 'i' (too), and čl. 45 fines 'druga' (another) legal person.

Conduct: the decision on the misdemeanour. A fine below the lowest amount (ZP čl. 19) and a conditional sentence (čl. 25) count as compliance with the Law;
a reprimand does not, since ZP čl. 27 allows it only where the fine laid down is at most 3.000 KM. Each presupposes liability.

**Priority.** ZP čl. 113 st. 2 names the law to apply. Across legal orders that shows the cantonal rule to be unlawful and does not settle the pair
(`docs/method/conflicts--fines-and-penalties.md`, "Čl. 113 of the FBiH misdemeanour law"): `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih4126

/-- On whom a fine would fall. -/
inductive Bearer where
  /-- a unit that ZP čl. 10 names -/
  | municipality
  | city
  | canton
  /-- a legal person ZP čl. 10 does not name, such as a public institution or a company -/
  | otherLegalPerson
  deriving Repr, DecidableEq

/-- Named in ZP čl. 10. -/
def Bearer.Exempt (b : Bearer) : Prop := b = .municipality ∨ b = .city ∨ b = .canton

structure Case where
  bearer : Bearer
  /-- the day of the omission, `YYYYMMDD` -/
  day : Nat
  /-- holder and creator of public records -/
  holderAndCreator : Bool
  /-- it keeps no record of them and does not keep them in order (čl. 10 st. 2 tač. a) -/
  breach : Bool
  /-- the omission was unlawful and culpable (ZP čl. 2 st. 2, 3) -/
  culpable : Bool
  deriving Repr

/-- The decision on the misdemeanour. -/
inductive Decision where
  /-- held liable and fined this amount, in KM -/
  | fined (amount : Nat)
  /-- held liable, the fine determined but suspended (ZP čl. 25) -/
  | conditional
  | notLiable
  deriving DecidableEq, Repr

/-- Law čl. 44 st. 1 tač. b, with the definitions (quoted above). Conditions: a holder and creator of records culpably does not register them or keep them in order, since the Law is in force. Compliant: a fine up to 5.000 KM or a conditional sentence. -/
def fineOwed : Norm Case Decision :=
  { source := { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o arhivskoj djelatnosti",
                gazette := "Narodne novine Županije Zapadnohercegovačke 14/26", article := "čl. 44 st. 1 tač. b, čl. 2 st. 1 tač. h, j, k, čl. 10 st. 2 tač. a" }
    enacted := 20260618
    scope := fun c => 20260618 ≤ c.day ∧ c.holderAndCreator = true ∧ c.breach = true ∧ c.culpable = true
    deontic := .duty fun _ d => (∃ x, d = .fined x ∧ 0 < x ∧ x ≤ 5000) ∨ d = .conditional }

/-- ZP čl. 10 (quoted above). Conditions: the bearer is one of the units it names; an act since the ZP is in force. Compliant: it is not held liable. -/
def notLiable : Norm Case Decision :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
                gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 10" }
    enacted := 20140814
    scope := fun c => c.bearer.Exempt ∧ 20140814 ≤ c.day
    deontic := .duty fun _ d => d = .notLiable }

/-- In October 2026 a municipal service culpably keeps no record of its files and leaves them in disorder. -/
def witness (b : Bearer) : Case := ⟨b, 20261012, true, true, true⟩

/-- The witness in words: the files come from the work of a municipal service, so their creator and holder is the municipality, a legal person. It broke čl. 10, so čl. 44 has it fined. ZP čl. 10 says that it cannot be liable. -/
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

theorem no_collision_if_only_liable (c : Case) : ¬ Collide fineOwedOnlyLiable notLiable c := by
  intro ⟨h1, h2, _⟩
  have h3 : c.bearer.Exempt := h2.1.1
  rw [h1.1.2] at h3
  rcases h3 with h3 | h3 | h3 <;> exact Bearer.noConfusion h3

end BihLaw.Findings.Bih4126
