import BihLaw.Defeasible

/-!
# BIH-2426, second formalization (MH-2271)

Written from the claim and the articles alone. The police officers law gives a severance payment (čl. 101 st. 1 tač. g) in the
amount the Government sets by a bylaw (čl. 102). The Government's decree gives three salaries on retirement (čl. 16 st. 1), the
collective agreement five (čl. 48 st. 1).

All situations lie after 28. 12. 2025, when the law entered into force, and within the 36 months of the agreement (čl. 74). The
decree, made under the earlier law, was kept: čl. 139 st. 1 ends only bylaws contrary to the new law, and čl. 101 and 102 name
no amount.
-/

namespace BihLaw.Findings.Bih2426CrossCheck

/-- One person's employment with the Ministry ends. Amounts in fening. -/
structure Situation where
  /-- An officer of the Uprava policije with police powers (law čl. 2; agreement čl. 1, 6 tač. b). -/
  policeOfficer : Bool
  /-- "prilikom odlaska u mirovinu": not the redundancy of law čl. 99. -/
  retires : Bool
  /-- The person's own salaries paid in the three months before. -/
  paidLast3 : Nat
  /-- The person's own salaries paid in the five months before. -/
  paidLast5 : Nat
  /-- The average monthly salary in the Federation last published by its statistics office. -/
  averageFbih : Nat
  deriving Repr, DecidableEq

/-! Conduct is a number: the severance payment paid, in fening. -/

def decreeAmount (s : Situation) : Nat := max s.paidLast3 (3 * s.averageFbih)

/-- "pet ostvarenih prosječnih neto plaća isplaćenih u prethodnih pet mjeseci": five times the average of five months is
their sum. -/
def agreementAmount (s : Situation) : Nat := max s.paidLast5 (5 * s.averageFbih)

def decreeSource : Source :=
  { jurisdiction := .canton "Posavski", rank := .bylaw
    act := "Uredba o plaćama, dodacima i naknadama policijskih službenika Županije Posavske"
    gazette := "Narodne novine Županije Posavske 11/14, 7/15, 8/15, 16/19, 4/22, 8/23"
    article := "čl. 16 st. 1 (under Zakon o policijskim službenicima 17/25 čl. 101 st. 1 tač. g, 102)" }

def agreementSource : Source :=
  { jurisdiction := .canton "Posavski", rank := .bylaw
    act := "Kolektivni ugovor za policijske službenike u Ministarstvu unutarnjih poslova Županije Posavske"
    gazette := "Narodne novine Županije Posavske 7/25"
    article := "čl. 48 st. 1" }

/-- Čl. 16 st. 1: "Policijski službenik ima pravo na otpremninu prilikom odlaska u mirovinu u iznosu od tri njegove plaće
isplaćene u prethodna tri mjeseca ili tri prosječne mjesečne plaće isplaćene u Federaciji prema posljednjem objavljenom podatku
federalnog Zavoda za statistiku, ako je to za njega povoljnije." Law čl. 102: the Government's bylaw sets "kriterije, uvjete i
iznose naknada". In force 1. 1. 2015 (čl. 21).

`outranks`: FBiH Zakon o radu čl. 141 st. 1 lets a collective agreement regulate rights "u skladu sa zakonom i drugim
propisima", and the decree is such a 'propis'. An inference: the agreement was not issued under the decree. -/
def decree : Norm Situation Nat :=
  { source := decreeSource
    enacted := 20150101
    scope := fun s => s.policeOfficer = true ∧ s.retires = true
    outranks := fun src => src.act = agreementSource.act
    deontic := .duty fun s c => c = decreeAmount s }

/-- Čl. 48 st. 1: "Prilikom odlaska u mirovinu uposleniku pripada pravo na otpremninu u visini njegovih pet ostvarenih
prosječnih neto plaća isplaćenih u prethodnih pet mjeseci, ili u visini pet prosječnih plaća isplaćenih u Federaciji …, ukoliko
je to za uposlenika povoljnije." `overrides`: čl. 2 st. 1, "… drugim pravnim propisima ne mogu se utvrditi manja prava", and
st. 2, "primjenjuje se za uposlenike najpovoljnije pravo". In force on signing, 30. 5. 2025 (čl. 78). -/
def agreement : Norm Situation Nat :=
  { source := agreementSource
    enacted := 20250530
    scope := fun s => s.policeOfficer = true ∧ s.retires = true
    overrides := fun _ => True
    deontic := .duty fun s c => c = agreementAmount s }

/-- An officer retires; each of the last five salaries was 2.500,00 KM, the average in the Federation is taken as
1.600,00 KM. -/
def witness : Situation :=
  { policeOfficer := true, retires := true, paidLast3 := 750000, paidLast5 := 1250000, averageFbih := 160000 }

/-- The agreement is later and claims priority; the decree stands above it. Nothing settles the pair. -/
theorem unsettled : ¬ Settled agreement decree ∧ ¬ Settled decree agreement :=
  ⟨fun h => h.2 .superior ⟨Or.inr (Or.inr rfl), fun h => h⟩,
   fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- Whenever the salary was the same in all five months and not nil, the two amounts differ. -/
theorem amounts_differ (s : Situation) (m : Nat) (hm : 0 < m) (h3 : s.paidLast3 = 3 * m) (h5 : s.paidLast5 = 5 * m) :
    decreeAmount s < agreementAmount s := by
  unfold decreeAmount agreementAmount
  omega

/-- **BIH-2426.** The decree gives the retiring officer 7.500,00 KM, the agreement 12.500,00 KM. -/
theorem conflict : GenuineConflict agreement decree := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled⟩
  intro c h
  have h1 : c = agreementAmount witness := h.1
  have h2 : c = decreeAmount witness := h.2
  rw [h1] at h2
  exact absurd h2 (by decide)

/-- Control: were the two acts of equal standing, the later agreement with its clause would prevail. -/
theorem settled_if_equal_standing : Settled agreement { decree with outranks := fun _ => False } := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun _ ⟨hb, ha⟩ => ha hb
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.1 (by decide)
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- Control: if the decree only set a minimum, paying five salaries would honour both. Its words are 'u iznosu od', and law
čl. 102 has the bylaw set the amounts. -/
theorem no_conflict_if_minimum :
    ¬ Collide agreement { decree with deontic := .duty fun s c => decreeAmount s ≤ c } witness :=
  fun h => h.2.2 (agreementAmount witness) ⟨rfl, (by decide : decreeAmount witness ≤ agreementAmount witness)⟩

end BihLaw.Findings.Bih2426CrossCheck
