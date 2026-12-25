import BihLaw.Defeasible

/-!
# BIH-1873: the acting director of a municipal kindergarten in Zapadnohercegovački kanton, for up to a year (preschool law čl. 34 st. 5) vs for up to six months (law on institutions čl. 41)

Zakon o predškolskom odgoju i naobrazbi (Narodne novine Županije Zapadnohercegovačke 7/98), čl. 34 st. 5: 'Ako se na raspisani natječaj nitko ne prijavi ili
nitko od prijavljenih ne bude izabran, natječaj će se ponoviti. Do imenovanja ravnatelja na temelju ponovljenog natječaja imenovat će se vršitelj dužnosti
ravnatelja, ali najdulje na vrijeme do godinu dana.'

Zakon o ustanovama (Narodne novine Županije Zapadnohercegovačke 7/98, 21/12, 2/21), čl. 41, as 2/21 čl. 5 amended it: 'Ako na temelju natječaja ravnatelj
ustanove ne bude izabran, upravno vijeće će imenovati vršitelja dužnosti ravnatelja, ali najduže do šest mjeseci.'

Modelling choices.
* Situation: an institution of the canton whose competition for a director elected nobody. A kindergarten is such an institution (preschool law čl. 1 st. 3,
  7, 32, 33 refer to the law on institutions). Conduct: the length in months of one appointment of an acting director; a year is twelve months.
* Kindergartens founded only by a domestic legal or natural person are outside čl. 34 st. 5 (`privateOnly`): čl. 35 takes them out of the rules on the
  choice and term of the director.
* **Reading of čl. 34 st. 5.** It is read as a permission: whoever appoints may choose any length up to a year. Read as a second upper limit
  that permits nothing, it collides with nothing, since an appointment of six months meets both (`no_collision_if_only_a_limit`).
* Who appoints is not modelled: čl. 41 names the board, čl. 34 st. 5 nobody, and st. 3 has the founder appoint the director.
* **Priority.** The preschool law is the special and earlier one, čl. 41 (since 20. 2. 2021) the general and later one; the two rules point opposite ways
  (`unsettled_specialis_posterior`). No clause orders them: čl. 37 to 40 of the law on institutions yield to other laws in their own words, čl. 41 does not.
  Whoever holds that an earlier special law always prevails over a later general one has the pair settled for the preschool law.
-/

namespace BihLaw.Findings.Bih1873

/-- An institution whose competition for a director elected nobody. -/
inductive Institution where
  /-- A kindergarten founded by a municipality, alone or together with a domestic person (preschool law čl. 6 st. 1 item 1, st. 2). -/
  | municipalKindergarten
  /-- A kindergarten founded only by a domestic legal or natural person (čl. 6 st. 1 item 2; excepted by čl. 35). -/
  | privateKindergarten
  | otherInstitution
  deriving DecidableEq, Repr

/-- The length of one appointment of an acting director, in months. -/
abbrev Months := Nat

def preschoolSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o predškolskom odgoju i naobrazbi"
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/98", article }

/-- Preschool law čl. 35: 'Odredbe ovoga Zakona koje se odnose na način izbora i trajanje mandata upravnog vijeća i ravnatelja ne primjenjuju se na dječji
vrtić koji je osnivala domaća pravna ili fizička osoba iz članka 6. stavka 1. točke 2. ovoga Zakona.' -/
def privateOnly : Exception Institution :=
  { source := preschoolSource "čl. 35"
    holds := fun i => i = .privateKindergarten }

/-- Preschool law čl. 34 st. 5 (quoted above). Conditions encoded: a kindergarten; a competition that elected nobody (the situation type). Allowed: an
acting director for at most a year. In force since 24. 6. 1998 (čl. 53). -/
def upToAYear : Norm Institution Months :=
  { source := preschoolSource "čl. 34 st. 5"
    enacted := 19980624
    scope := fun i => i = .municipalKindergarten ∨ i = .privateKindergarten
    exceptions := [privateOnly]
    deontic := .permission fun _ m => m ≤ 12 }

/-- Law on institutions čl. 41 (quoted above). Conditions encoded: every institution; a competition that elected nobody (the situation type). Compliant: an
acting director for at most six months. 2/21, which wrote the six months, is in force since 20. 2. 2021. -/
def upToSixMonths : Norm Institution Months :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o ustanovama"
        gazette := "Narodne novine Županije Zapadnohercegovačke 7/98, 21/12, 2/21", article := "čl. 41" }
    enacted := 20210220
    scope := fun _ => True
    deontic := .duty fun _ m => m ≤ 6 }

theorem year_applies : upToAYear.applies .municipalKindergarten := by
  refine ⟨Or.inl rfl, fun e he hh => ?_⟩
  have he' : e = privateOnly := List.mem_singleton.mp he
  subst he'
  exact Institution.noConfusion hh

/-- The preschool law's rule is the special one. -/
theorem special : PrevailsBy .specialis upToAYear upToSixMonths :=
  ⟨rfl, rfl, fun _ _ => trivial, .otherInstitution, trivial, fun h => h.elim (fun h => Institution.noConfusion h) (fun h => Institution.noConfusion h)⟩

/-- Čl. 41, as 2/21 amended it, is the later one. -/
theorem later : PrevailsBy .posterior upToSixMonths upToAYear :=
  ⟨rfl, rfl, (by decide : "Zakon o ustanovama" ≠ "Zakon o predškolskom odgoju i naobrazbi"),
    (by decide : 0 < 19980624), (by decide : 19980624 < 20210220)⟩

/-- Every length above six months and up to a year is allowed by the one law and barred by the other. -/
theorem collide_between (m : Months) (h6 : 6 < m) (h12 : m ≤ 12) :
    Collide upToAYear upToSixMonths .municipalKindergarten :=
  ⟨year_applies, Norm.applies_of_no_exceptions rfl trivial, m, h12, fun h => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h6 h)⟩

/-- The competition for the director of a municipal kindergarten elects nobody, and an acting director is appointed for eight months until the repeated
competition ends: within the year of čl. 34 st. 5, beyond the six months of čl. 41. -/
theorem conflict : GenuineConflict upToAYear upToSixMonths :=
  ⟨.municipalKindergarten, collide_between 8 (by decide) (by decide), unsettled_specialis_posterior special later⟩

/-- Control: a private kindergarten is under čl. 41 alone. -/
theorem no_collision_private : ¬ Collide upToAYear upToSixMonths .privateKindergarten :=
  not_collide_of_defeated_left ⟨privateOnly, List.mem_singleton.mpr rfl, rfl⟩

/-- Čl. 34 st. 5 read as an upper limit only, which permits nothing. -/
def onlyALimit : Norm Institution Months :=
  { upToAYear with deontic := .duty fun _ m => m ≤ 12 }

/-- Then nothing collides: an appointment of six months meets both. -/
theorem no_collision_if_only_a_limit (i : Institution) : ¬ Collide onlyALimit upToSixMonths i :=
  fun h => h.2.2 6 ⟨(by decide : 6 ≤ 12), Nat.le_refl 6⟩

end BihLaw.Findings.Bih1873
