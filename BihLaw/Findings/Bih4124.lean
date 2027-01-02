import BihLaw.Defeasible

/-!
# BIH-4124: a municipality that does not keep its records in order, Unsko-sanski kanton: the creator and holder of public records is fined 1.000 to 5.000 KM (Zakon o arhivskoj djelatnosti čl. 48 st. 1) vs a municipality cannot be liable for a misdemeanour (FBiH Zakon o prekršajima čl. 10)

Formalized in MH-3661, decided like BIH-1512, BIH-2507 and BIH-2588. Zakon o arhivskoj djelatnosti ("the Law"): Službeni glasnik Unsko-sanskog kantona 6/99, 10/03, in force 10. 8. 1999 (čl. 51); 10/03 did not touch čl. 5, 7 and 48.
FBiH Zakon o prekršajima (ZP): Službene novine Federacije BiH 63/14, in force 14. 8. 2014; 19/25 did not touch čl. 2, 10, 113.

* Law čl. 5 st. 1: public records come from the work of 'organa državne vlasti, organa lokalne samouprave i uprave, javnih ustanova i javnih preduzeća, …
  (u daljem tekstu: stvaraoci javne arhivske i registraturne građe)'.
* Law čl. 3 st. 5: holders are 'pravne i fizičke osobe koje su vlasnici ili posjednici građe koji njome upravljaju ili je drže po bilo kojem osnovu'.
* Law čl. 7 st. 1: 'Stvaraoci i posjednici javne arhivske i registraturne građe dužni su: - savjesno je evidentirati i čuvati u sređenom stanju …'
* Law čl. 48 st. 1 alineja 2: 'Novčanom kaznom od 1.000,00 KM do 5.000,00 KM kaznit će se za prekršaj: … stvaratelj i imalac javne i registraturne građe te posjednici
  arhivske građe ne izvrše li svoje obaveze iz člana 7., 8. i 9.'
* Law čl. 48 st. 3: 'Odgovorna osoba stvaraoca i imaoca' is fined apart; not affected.
* ZP čl. 10: 'Za prekršaj ne mogu biti odgovorni Federacija, kanton, grad, općina i mjesne zajednice.' No exception.
* ZP čl. 2 st. 2: liability presupposes a culpable unlawful act or omission; st. 6: 'Prekršaj mogu počiniti fizička i pravna lica.'
* ZP čl. 12 st. 1, čl. 15 st. 1: the ZP covers misdemeanours laid down by cantonal laws.
* ZP čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**Who is fined.** The creator of public records, a name čl. 5 gives to the bodies of local self-government in so many words. A municipal body is a part of the municipality, which is the legal person (Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine, 49/06, 51/09, čl. 6: 'Jedinica lokalne samouprave ima svojstvo pravnog lica.').
If the fine falls on the municipality, ZP čl. 10 excludes it (`conflict`); if on the body itself, which is no person in law, ZP čl. 2 st. 6 does (`conflict_body_itself`).
A service given legal personality of its own (Zakon o organizaciji organa uprave, 35/05, čl. 54 st. 3) is outside ZP čl. 10 (`no_collision_other`).

**The reading not taken.** A penal provision is read strictly, and the Law could mean only those who can be liable under the ZP. Then nothing collides
(`no_collision_if_only_liable`) and the fine keeps its other addressees. Against it: the definition names these bodies, and čl. 48 st. 1 also fines the 'tijelo' that decides to divide records or to end a creator (alineja 1 and 3), and čl. 48 st. 3 the responsible person of the same creator.

Conduct: the decision on the misdemeanour. A fine below the lowest amount (ZP čl. 19) and a conditional sentence (čl. 25) count as compliance with the Law;
a reprimand does not, since ZP čl. 27 allows it only where the fine laid down is at most 3.000 KM. Each presupposes liability.

**Priority.** ZP čl. 113 st. 2 names the law to apply. Across legal orders that shows the cantonal rule to be unlawful and does not settle the pair
(`docs/method/conflicts--fines-and-penalties.md`, "Čl. 113 of the FBiH misdemeanour law"): `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih4124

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

structure Case where
  bearer : Bearer
  /-- the day of the omission, `YYYYMMDD` -/
  day : Nat
  /-- a creator and holder of public records in the sense of čl. 3 st. 5 and čl. 5 st. 1 -/
  publicCreator : Bool
  /-- it does not register the records or keep them in order (čl. 7 st. 1) -/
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

/-- Law čl. 48 st. 1 alineja 2, with čl. 5 and 7 (quoted above). Conditions: a creator and holder of public records culpably does not register them or keep them in order, since the Law is in force. Compliant: a fine up to 5.000 KM or a conditional sentence. -/
def fineOwed : Norm Case Decision :=
  { source := { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o arhivskoj djelatnosti",
                gazette := "Službeni glasnik Unsko-sanskog kantona 6/99, 10/03", article := "čl. 48 st. 1 alineja 2, čl. 5 st. 1, čl. 7 st. 1" }
    enacted := 19990810
    scope := fun c => 19990810 ≤ c.day ∧ c.publicCreator = true ∧ c.breach = true ∧ c.culpable = true
    deontic := .duty fun _ d => (∃ x, d = .fined x ∧ 0 < x ∧ x ≤ 5000) ∨ d = .conditional }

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

/-- In March 2026 a municipal service culpably leaves its records unregistered and in disorder. -/
def witness (b : Bearer) : Case := ⟨b, 20260310, true, true, true⟩

/-- The witness in words: the municipal service is a creator of public records by čl. 5 and broke čl. 7, so čl. 48 has the creator fined. The legal person is the municipality, which ZP čl. 10 says cannot be liable. -/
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

end BihLaw.Findings.Bih4124
