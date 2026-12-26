import BihLaw.Findings.Bih3398

/-!
# BIH-3400: employment ends when the worker meets the conditions for a pension, which differ by sex (Brčko Zakon o radu čl. 110 tač. c with RS Zakon o penzijskom i invalidskom osiguranju čl. 41, 42) vs no different treatment by sex in dismissal (state Zakon o zabrani diskriminacije čl. 2, 6)

Formalized in MH-2397, as a permission conflict. The result rests on the two open terms of čl. 5 of the state law.

**The District's law**, čl. 110 tač. c: employment ends 'kad radnik ispuni uslove za sticanje prava na penziju u skladu s propisima o penzijskom i invalidskom osiguranju entiteta …, ako se poslodavac i radnik drugačije
ne dogovore'. The end comes by law, but only where no agreement is made, and the clause leaves the employer free to make none. It thus allows the employer to let a woman go at an age and length of insurance at which a man stays. An
employer that offers her the agreement honours both laws (`both_stay`), so the pair is no conflict of duties. That the employer's silence counts: ZZD čl. 3 st. 1 names 'djelovanje ili propuštanje
djelovanja', and čl. 6 tač. a 'otpuštanja s posla'.

**The RS pension law** takes in persons employed in the District (čl. 11 tač. b, v). Čl. 41: 65 years and 15 years of insurance, both sexes. Čl. 42 st. 1: 60 years of age and 40 years of 'penzijskog staža'. Čl. 42 st. 2:
'Osiguranik žena …' 58 years of age and 35 years of 'staža osiguranja'. The transitional ages of čl. 178 ended with 2024. The RS law gives women an earlier *right*; the District's law makes of it the end of the job.

**Priority.** As in BIH-3398: čl. 1 of the District's law gives way to a 'posebni zakon' only, and the general ban of the state law is not one (`settled_if_special_law` for the other reading).

**ZZD čl. 5 tač. d** excepts measures that 'određuju maksimalnu starosnu dob najprimjereniju za prekid radnog odnosa i određuju starosnu dob kao uslov za penzionisanje', if proportionate. It speaks of age and does not say that the
age may differ by sex. It is given its widest reach here: the exception `proportionate` supposes that the measure falls under the list.

**Modelling choices.** Who acts: the employer. Two workers, a woman and a man, on the same work with the same age and the same insurance, neither with service counted at an increased rate (čl. 43; the District's law counts special
service only on request) nor in the police or prison services of čl. 42 st. 3.
-/

namespace BihLaw.Findings.Bih3400

open BihLaw BihLaw.Findings.Bih3398

/-- What the woman and the man have in common; both want to stay. -/
structure TwoWorkers where
  /-- 'godina života' -/
  age : Nat
  /-- 'staža osiguranja', in years -/
  insurance : Nat
  /-- 'penzijskog staža', in years -/
  pensionService : Nat
  deriving Repr

/-- Who stays in employment. -/
structure Stays where
  woman : Bool
  man : Bool
  deriving Repr

/-- RS pension law čl. 41 and 42 st. 1, for every insured person. -/
def generalConditions (s : TwoWorkers) : Prop :=
  (65 ≤ s.age ∧ 15 ≤ s.insurance) ∨ (60 ≤ s.age ∧ 40 ≤ s.pensionService)

/-- With čl. 42 st. 2: 'Osiguranik žena … kada navrši 58 godina života i 35 godina staža osiguranja'. -/
def womansConditions (s : TwoWorkers) : Prop :=
  generalConditions s ∨ (58 ≤ s.age ∧ 35 ≤ s.insurance)

/-- Čl. 110 tač. c (quoted above) with čl. 42. Conditions: the woman meets the conditions for a pension and the man, of the same age and insurance, does not. Allowed: every decision that keeps him, with or without an
agreement with her. -/
def endAtPension : Norm TwoWorkers Stays :=
  { source := labourSource "čl. 110 tač. c"
    enacted := 20200101
    scope := fun s => womansConditions s ∧ ¬ generalConditions s
    deontic := .permission fun _ c => c.man = true }

/-- ZZD čl. 2 st. 1 ('spola'), čl. 2 st. 2, čl. 6 tač. a ('otpuštanja s posla'). Two workers alike but for their sex are treated alike; every case of the situation type is such a pair. Exceptions: čl. 5, both sentences. -/
def equalTreatment : Norm TwoWorkers Stays :=
  { source := stateSource "čl. 2 st. 1 i 2, čl. 6 tač. a"
    enacted := 20090805
    scope := fun _ => True
    exceptions := [{ source := stateSource "čl. 5", holds := fun s => (justified TwoWorkers).Holds s },
      { source := stateSource "čl. 5 tač. a do h", holds := fun s => (proportionate TwoWorkers).Holds s }]
    deontic := .duty fun _ c => c.woman = c.man }

/-- 58 years of age, 35 years of insurance. -/
def witness : TwoWorkers := { age := 58, insurance := 35, pensionService := 35 }

/-- The witness in words: an employer in Brčko has a woman and a man insured in Republika Srpska, both 58 with 35 years of insurance, on the same work. Both want to stay. It makes no agreement with her, as čl. 110 tač. c lets it, and her
employment ends; his goes on. The state law forbids that difference, unless a court finds it justified or proportionate under čl. 5. -/
theorem conflict (h1 : ¬ (justified TwoWorkers).Holds witness) (h2 : ¬ (proportionate TwoWorkers).Holds witness) :
    GenuineConflict endAtPension equalTreatment := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr ⟨by decide, by decide⟩, ?_⟩, ⟨trivial, ?_⟩, ⟨false, true⟩, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro h
    rcases h with ⟨h, _⟩ | ⟨h, _⟩ <;> exact absurd h (by decide)
  · intro e he hh
    simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact h1 hh
    · exact h2 hh

/-! ## Controls -/

/-- From 65 years on, with 15 years of insurance, the conditions are the same for both and nothing collides. -/
theorem no_collision_from_65 (s : TwoWorkers) (ha : 65 ≤ s.age) (hi : 15 ≤ s.insurance) : ¬ Collide endAtPension equalTreatment s :=
  fun hc => hc.1.1.2 (Or.inl ⟨ha, hi⟩)

/-- If a court finds the difference justified, nothing collides. -/
theorem no_collision_if_justified (s : TwoWorkers) (h : (justified TwoWorkers).Holds s) : ¬ Collide endAtPension equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- An employer that agrees with the woman that she stays honours both laws. -/
theorem both_stay (s : TwoWorkers) :
    (∃ p, endAtPension.deontic = .permission p ∧ p s ⟨true, true⟩) ∧ ∃ f, equalTreatment.deontic = .duty f ∧ f s ⟨true, true⟩ :=
  ⟨⟨_, rfl, rfl⟩, _, rfl, rfl⟩

/-- The reading of čl. 1 not taken: were the state law a 'posebni zakon', the pair would be settled for it. -/
theorem settled_if_special_law :
    Settled equalTreatment { endAtPension with yields := fun src => src.act = "Zakon o zabrani diskriminacije" } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by unfold SameOrder; decide)
  | posterior => exact absurd hp.1 (by unfold SameOrder; decide)
  | express => exact hp.elim id (fun h => h.1)
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by unfold SameOrder; decide)
    · exact absurd h (by decide)
    · exact h

end BihLaw.Findings.Bih3400
