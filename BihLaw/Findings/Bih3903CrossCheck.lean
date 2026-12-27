import BihLaw.Defeasible

/-!
# BIH-3903, cross-check (MH-2606): fine up to 20.000 KM for any 'lice' vs at most 10.000 KM for a natural person

Written from the articles, before the first module was opened.

* Zakon o privrednim društvima (ZPD), Službene novine Federacije BiH 81/15 (published 21. 10. 2015, in force the next day), 75/21 (did not touch
  čl. 371), čl. 371: 'Za prekršaj bit će kažnjeno novčanom kaznom u iznosu od 50,00 KM do 20.000,00 KM lice koje: a) u društvu osnuje ili
  organizira osnivanje organizacija, ili provodi aktivnosti protivno odredbama člana 43. ovog zakona; b) ne obrazloži nepotpisivanje zapisnika ili
  neosnovano odbije potpisati zapisnik suprotno odredbama člana 241. ovog zakona.'
* Zakon o prekršajima (ZP), Službene novine Federacije BiH 63/14 (in force 14. 8. 2014), 19/25 (did not touch čl. 12, 22, 113), čl. 22 st. 5: 'Za prekršaj propisan
  zakonom novčana kazna može se propisati za fizičko lice do 10.000,00 KM, za odgovornu osobu u pravnom licu do 20.000,00 KM, a za pravno lice do
  200.000,00 KM.' Čl. 22 st. 6: a craftsman, up to 20.000 KM. Čl. 12 st. 2: bodies may lay down penalties only 'u granicama koje određuje ovaj zakon'.
* ZP čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**Who.** 'Lice' in čl. 371 is everyone: a natural person, a responsible person, a legal person. (Čl. 367 to 370 fine the company, its
responsible person, the boards and the secretary apart.) The ceiling of 10.000 KM is for a natural person who is not a responsible person or a craftsman acting as such.
A 'odgovorna osoba' is entrusted with a circle of tasks (Krivični zakon FBiH čl. 2 st. 6, taken over by ZP čl. 3 st. 3); whoever signs the minutes may be one, an employee who founds a club is not.

**The collision.** ZPD čl. 371 lets the court fine such a person 15.000 KM; the ZP allows no more than 10.000. ZP čl. 22 st. 5 is worded for the
legislator; čl. 113 st. 2 tells whoever applies the laws to apply the ZP (the other reading: `no_collision_if_legislator_only`).
The special bases of čl. 22 st. 2 (multiples and percentages) do not arise: čl. 371 has a range in KM.

**Priority.** The ZPD is later; the clause of čl. 113 st. 2 points to the ZP. Neither norm is the narrower (`not_special`).
-/

namespace BihLaw.Findings.Bih3903CrossCheck

inductive Offender where
  /-- A natural person who acts neither as a responsible person nor as a craftsman. -/
  | natural
  | responsible
  | craftsman
  | legal
  deriving DecidableEq

inductive Offence where
  /-- ZPD čl. 371 tač. a. -/
  | foundsOrganisation
  /-- ZPD čl. 371 tač. b. -/
  | minutes
  /-- Another misdemeanour laid down by a law. -/
  | otherByLaw
  /-- One laid down by a decree or decision (ZP čl. 22 st. 7). -/
  | byBylaw
  deriving DecidableEq

/-- A person found responsible for a misdemeanour. -/
structure Case where
  offender : Offender
  offence : Offence

def companySource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o privrednim društvima",
    gazette := "Službene novine Federacije BiH 81/15, 75/21", article := "čl. 371" }

def misdemeanourSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 22 st. 5" }

/-- ZPD čl. 371 (quoted above): for either offence, by any person, a fine (in KM) from 50 to 20.000 may be imposed. -/
def range : Norm Case Nat :=
  { source := companySource
    enacted := 20151022
    scope := fun s => s.offence = .foundsOrganisation ∨ s.offence = .minutes
    deontic := .permission fun _ km => 50 ≤ km ∧ km ≤ 20000 }

/-- ZP čl. 22 st. 5 with čl. 12 st. 2 (quoted above): a natural person's fine for a misdemeanour laid down by law is at most 10.000 KM. The law applies
where other laws of the Federation are contrary to it (čl. 113 st. 2). -/
def ceiling : Norm Case Nat :=
  { source := misdemeanourSource
    enacted := 20140814
    scope := fun s => s.offender = .natural ∧ s.offence ≠ .byBylaw
    overrides := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ km => km ≤ 10000 }

/-- An employee, no responsible person, who founds a debating club in the company. -/
def witness : Case := ⟨.natural, .foundsOrganisation⟩

/-- An employee who certifies the minutes ('lica koja ovjeravaju zapisnik', čl. 241 st. 4) and refuses to sign without giving reasons. -/
def witnessMinutes : Case := ⟨.natural, .minutes⟩

theorem clause_for_ceiling : PrevailsBy .express ceiling range := Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩

theorem range_is_later : PrevailsBy .posterior range ceiling := ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The rules point opposite ways. -/
theorem unsettled : ¬ Settled range ceiling ∧ ¬ Settled ceiling range :=
  ⟨fun h => h.2 .express clause_for_ceiling, fun h => h.2 .posterior range_is_later⟩

/-- The witness in words: an employee who is no responsible person founds a debating club in the company. Čl. 371 lets the court impose 15.000 KM; the
ZP allows at most 10.000 KM for a natural person. -/
theorem conflict : GenuineConflict range ceiling :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, 15000, by decide, by decide⟩, unsettled⟩

/-- The same for the minutes. -/
theorem conflict_minutes : GenuineConflictAt range ceiling witnessMinutes :=
  ⟨⟨Norm.applies_of_no_exceptions rfl (Or.inr rfl), Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, 15000, by decide, by decide⟩, unsettled⟩

/-- Neither norm is the narrower: a responsible person under čl. 371, and a natural person's other misdemeanour. -/
theorem not_special : ¬ MoreSpecific range ceiling ∧ ¬ MoreSpecific ceiling range :=
  ⟨not_moreSpecific_of (t := ⟨.responsible, .minutes⟩) (Or.inr rfl) (fun h => Offender.noConfusion h.1),
    not_moreSpecific_of (t := ⟨.natural, .otherByLaw⟩) ⟨rfl, by decide⟩
      (fun h => h.elim (fun h => Offence.noConfusion h) (fun h => Offence.noConfusion h))⟩

/-- Control: for a responsible person, a craftsman or a legal person this ceiling is not met. -/
theorem no_collision_for_others (s : Case) (h : s.offender ≠ .natural) : ¬ Collide range ceiling s :=
  fun hc => h hc.2.1.1.1

/-- Reading not taken: čl. 22 st. 5 binds only who lays fines down, so it asks nothing of the court. -/
def ceilingForLegislator : Norm Case Nat := { ceiling with deontic := .duty fun _ _ => True }

/-- Control: on that reading no fine collides. -/
theorem no_collision_if_legislator_only (s : Case) : ¬ Collide range ceilingForLegislator s :=
  fun ⟨_, _, _, _, h⟩ => h trivial

/-- Reading not taken: the clause of čl. 113 st. 2 does not reach later laws. -/
def ceilingNoClause : Norm Case Nat := { ceiling with overrides := fun _ => False }

/-- Control: on that reading the later company law prevails. -/
theorem settled_if_clause_not_prospective : Settled range ceilingNoClause := by
  refine ⟨⟨.posterior, rfl, range_is_later⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_special.2 hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express => exact hp.elim (fun h => h) (fun h => h.1)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.1 (by decide)
    · exact h

end BihLaw.Findings.Bih3903CrossCheck
