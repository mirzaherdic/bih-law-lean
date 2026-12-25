import BihLaw.Defeasible

/-!
# BIH-1544, cross-check (MH-1419)

Second formalization, written without reading `BihLaw.Findings.Bih1544` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1419 and the texts in `corpus/`.

**The texts.**
* Agreement čl. 30 st. 1: "Zbog prirode poslova koje obavljaju, njihove složenosti, rizika, odgovornosti, ovlaštenja koja primjenjuju …
  policijski službenici imaju pravo na poseban dodatak na platu utvrđen od njihove osnovne plate, i to: a) 50% - …
  Sektor kriminalističke policije … Specijalnu policijsku jedinicu, izuzev rukovodioca …, b) 45% - policijski službenici koji su
  rješenjem raspoređeni u odjeljenja kriminalističke policije policijskih uprava, Odjeljenje za saobraćajne istrage, policijski
  komesar i rukovodioci … i ostali policijski službenici." St. 2: the two exclude each other.
* Law of 2006, čl. 87 st. 1: "Zavisno od rizika, odgovornosti, složenosti ili posebnih radnih uvjeta na određenim radnim mjestima,
  ministar na prijedlog policijskog komesara odlučuje o trajnom određenom dodatku …" St. 3: "Dodatak za posebne uvjete rada iznosi do
  30% od osnovne plaće." St. 4: "Uz dodatak iz stava 3. ovog člana, u posebnim okolnostima i na prijedlog policijskog komesara, ministar
  će odrediti veći trajni dodatak za pojedina radna mjesta. Taj dodatak iznosi 10% od osnovne plaće."
* Law of 2018, čl. 95 st. 2: the officers have the right to a special supplement "u skladu sa zakonom iz člana 92.", the pay law not
  yet adopted.

**Reading.** One supplement: the grounds are the same (complexity, risk, responsibility), the base is the basic salary in both, and
neither act has a second supplement for them. The minister's decisions of st. 1 and 4 are facts of the case. St. 4 is read in
the way most generous to the officer: 10 points on top of the 30, together at most 40. The federal čl. 34 (45/10), which leaves the
amount of supplements to the cantonal government, does not set the canton's own law aside, and the agreement does not invoke it.

**Why the old law still applies.** Law of 2018, čl. 133 st. 2: "odredbe Poglavlja VI - PRIMANJA POLICIJSKIH SLUŽBENIKA, od člana 84.
do člana 96. … će se nastaviti primjenjivati do donošenja Zakona o platama i naknadama policijskih službenika Kantona Sarajevo".
The corpus records no such pay law; its absence is a condition of the law's norm.

**Conduct.** A number: the supplement paid, in percent of the basic salary.

**Priority.**
* Čl. 93 of the law of 2018: collective agreements "primjenjuju se na policijske službenike, ukoliko nije drugačije određeno ovim
  zakonom". The law does not give way to the agreement. Čl. 133 st. 2 is a provision of that law, so what it keeps is determined by it.
* Agreement čl. 3 st. 3: "Ako je neko pravo iz radnog odnosa različito uređeno odredbama važećeg Zakona o radu ili drugim propisima
  koji definišu radnopravne odnose, ovim ili drugim kolektivnim ugovorom, … za uposlenike se primjenjuje najpovoljnije pravo." It makes
  the agreement give way where a regulation gives more. Where the agreement gives more, a clause of the lower act cannot
  set the law aside.
* Zakon o radu FBiH čl. 19 st. 3 (the most favourable right) speaks of a right regulated by 'ovim zakonom, kolektivnim ugovorom,
  pravilnikom o radu ili ugovorom o radu': it names no other law. Čl. 141 st. 1 wants the agreement 'u skladu sa zakonom i drugim
  propisima'.

-/

namespace BihLaw.Findings.Bih1544CrossCheck

open BihLaw

/-- An officer whose supplement for special conditions of work is determined. -/
structure Situation where
  /-- a police officer employed in the Uprava policije of Kanton Sarajevo (law of 2018 čl. 2 st. 1 and 2; agreement čl. 1 and 2) -/
  officer : Bool
  /-- the pay is for a time in which the agreement is applied: 1. 1. 2026 to 31. 12. 2027 (čl. 81; at most three months longer, čl. 74 st. 2) -/
  agreementApplied : Bool
  /-- the Zakon o platama i naknadama policijskih službenika Kantona Sarajevo has been adopted (law of 2018 čl. 133 st. 2) -/
  payLawAdopted : Bool
  /-- assigned to the Sektor kriminalističke policije or the Specijalna policijska jedinica, not as one of the heads excepted (agreement
  čl. 30 st. 1 tač. a) -/
  fiftyPercentUnit : Bool
  /-- the minister, on the commissioner's proposal, has decided on a supplement for the post (čl. 87 st. 1) -/
  postHasSupplement : Bool
  /-- the minister has set the further supplement for the single post in special circumstances (čl. 87 st. 4) -/
  postHasFurther : Bool
  deriving DecidableEq, Repr

/-- The collective agreement of the police of Kanton Sarajevo. The corpus gives it the rank `bylaw`: the schema has none for an
agreement, and Zakon o radu čl. 141 st. 1 wants it 'u skladu sa zakonom i drugim propisima', so it stands below a law. -/
def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 13/26"
    article := article }

/-- The pay chapter (čl. 84–96) of the law of 2006, kept in application by čl. 133 st. 2 of the law of 2018 (38/18). -/
def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o policijskim službenicima Kantona Sarajevo (25/06)"
    gazette := "Službene novine Kantona Sarajevo 25/06, 4/08"
    article := article }

/-- The most čl. 87 st. 3 and 4 let the post carry. -/
def lawMaximum (s : Situation) : Nat := if s.postHasFurther then 40 else 30

/-- Agreement čl. 30 st. 1 tač. b: every officer not under tač. a. Exception, čl. 3 st. 3: the law would give more. -/
def agreement : Norm Situation Nat where
  source := kuSource "čl. 30 st. 1 tač. b"
  scope s := s.officer = true ∧ s.agreementApplied = true ∧ s.fiftyPercentUnit = false
  exceptions := [⟨kuSource "čl. 3 st. 3", fun s => 45 < lawMaximum s⟩]
  deontic := .duty fun _ c => c = 45

/-- Law of 2006 čl. 87 st. 3 and 4, for a post on which the minister has decided under st. 1. -/
def law : Norm Situation Nat where
  source := lawSource "čl. 87 st. 3, 4"
  scope s := s.officer = true ∧ s.payLawAdopted = false ∧ s.postHasSupplement = true
  deontic := .duty fun s c => c ≤ lawMaximum s

theorem lawMaximum_le (s : Situation) : lawMaximum s ≤ 40 := by
  unfold lawMaximum
  split <;> decide

/-- Every officer both provisions govern is in the conflict, also with the further 10%. -/
theorem conflict_at (s : Situation) (ha : agreement.scope s) (hl : law.scope s) : GenuineConflictAt agreement law s := by
  have hm := lawMaximum_le s
  refine ⟨⟨⟨ha, ?_⟩, ⟨hl, ?_⟩, ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
  · intro e he
    simp only [agreement, List.mem_singleton] at he
    subst he
    show ¬ (45 < lawMaximum s)
    omega
  · intro e he; cases he
  · intro c h
    have h₁ : c = 45 := h.1
    have h₂ : c ≤ lawMaximum s := h.2
    omega

/-- An officer of a police station on a post for which the minister set both the supplement and the further one, paid in 2026: the
agreement orders 45% of the basic salary, the law allows at most 40%. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨⟨true, true, false, false, true, true⟩, conflict_at _ ⟨rfl, rfl, rfl⟩ ⟨rfl, rfl, rfl⟩⟩

end BihLaw.Findings.Bih1544CrossCheck
