import BihLaw.Defeasible

/-!
# BIH-3500, cross-check (MH-2560)

Second formalization, written without reading `BihLaw.Findings.Bih3500` or the finding's explanation
(`docs/method/cross-check.md`).

* Zakon o srednjem obrazovanju i vaspitanju, čl. 45 st. 12: the pupil "ima mentora, kojeg je poslodavac odredio da
  realizuje praktičnu nastavu"; st. 13: "Mentor je lice koje je u radnom odnosu kod poslodavca i ima položen ispit za
  mentora, koji se polaže u Privrednoj komori." No other condition; čl. 46 st. 5 has the minister issue the rulebook
  "o načinu obrazovanja učenika", not on who may be a mentor.
* Krivični zakonik, čl. 86 st. 3: "Pravne posljedice osude mogu se odrediti samo zakonom i nastupaju po sili zakona
  kojim su propisane."; čl. 87 st. 2 tač. 1: "zabrana vršenja određenih poslova ili funkcija u … privrednim društvima i
  u drugim pravnim licima" is such a consequence; čl. 89 st. 4: after a served, pardoned or time-barred prison sentence
  the convicted "i prije rehabilitacije uživaju sva prava utvrđena ustavom, zakonima ili drugim propisima, osim onih
  koja su im ograničena usljed izrečene mjere bezbjednosti ili usljed nastupanja pravne posljedice osude".
* Rulebook (5/24), čl. 15 st. 4: a mentor "је лице које није правоснажном пресудом осуђивано, нити је против њега
  покренут кривични поступак за кривична дјела … фалсификовање јавне исправе …"; st. 5: "За рад са ученицима
  послодавац не може одредити лице које не испуњава услове из става 4. овог члана."

**Is there a law with the same bar?** čl. 102 st. 4 of the school law has the same list of offences, but for "Rad u
školi" (chapter IX, "Radnici škole"), and čl. 129 st. 2 tač. 3 for the school's director. A mentor is the employer's
employee and works at the employer's (čl. 45 st. 2, 13), so neither covers the mentor. That the law's two conditions
are complete is a reading; čl. 86 st. 3 supports it: a bar for a conviction would have to stand in a law.
-/

namespace BihLaw.Findings.Bih3500CrossCheck

open BihLaw

/-- An employer choosing the mentor of a pupil who does practical training with it. -/
structure Choice where
  /-- "u radnom odnosu kod poslodavca" -/
  employed : Bool
  /-- "ima položen ispit za mentora" -/
  examPassed : Bool
  /-- convicted by a final judgment of an offence listed in čl. 15 st. 4 (here forging a public document) -/
  convictedOfListed : Bool
  /-- criminal proceedings started for a listed offence -/
  proceedingsForListed : Bool
  /-- entered in the register of persons convicted of sexual offences against children -/
  inRegister : Bool
  /-- the conviction was to prison and the sentence is served, pardoned or time-barred (KZ čl. 89 st. 4) -/
  prisonOver : Bool
  /-- the conviction is erased (KZ čl. 89 st. 1: "osuđeni se smatra neosuđivanim") -/
  rehabilitated : Bool
  /-- a security measure imposed by the court bars the work -/
  securityMeasure : Bool
  /-- a legal consequence of the conviction set by a **law** bars the work -/
  consequenceByLaw : Bool
  deriving Repr, DecidableEq

/-- Whether the employer appoints the person as mentor. -/
inductive Act where
  | appoint
  | refrain
  deriving Repr, DecidableEq

def schoolLaw : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju"
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26"
    article := "čl. 45 st. 12, 13" }

def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

def rulebook : Source :=
  { jurisdiction := .rs, rank := .bylaw
    act := "Правилник о начину образовања ученика у дуалном систему образовања и практичној настави код послодавца"
    gazette := "Službeni glasnik Republike Srpske 5/24", article := "čl. 15 st. 4, 5" }

/-- What may limit a convicted person's rights: "osim onih koja su im ograničena usljed izrečene mjere bezbjednosti ili
usljed nastupanja pravne posljedice osude" (čl. 89 st. 4), the latter only by law (čl. 86 st. 3). -/
def lawfulLimits : List (Exception Choice) :=
  [{ source := kz "čl. 89 st. 4", holds := fun s => s.securityMeasure = true },
   { source := kz "čl. 86 st. 3", holds := fun s => s.consequenceByLaw = true }]

/-- čl. 45 st. 12, 13 with KZ čl. 86 st. 3: the employer may appoint its employee who passed the mentor's exam, unless a
security measure or a consequence set by law bars the person. -/
def mayAppoint : Norm Choice Act where
  source := schoolLaw
  scope s := s.employed = true ∧ s.examPassed = true
  exceptions := lawfulLimits
  deontic := .permission fun _ c => c = .appoint

/-- KZ čl. 89 st. 4: once the prison sentence is over, the convicted person has every right the laws give, here to be
appointed under čl. 45 st. 12, 13, with the same two limits. -/
def enjoysRights : Norm Choice Act where
  source := kz "čl. 89 st. 4"
  scope s := s.employed = true ∧ s.examPassed = true ∧ s.convictedOfListed = true ∧ s.prisonOver = true
  exceptions := lawfulLimits
  deontic := .permission fun _ c => c = .appoint

/-- Rulebook čl. 15 st. 4, 5: a person convicted of, or prosecuted for, a listed offence, or in the register, may not be
appointed. An erased conviction no longer counts (KZ čl. 89 st. 1), so it is not a conviction here. -/
def mustNotAppoint : Norm Choice Act where
  source := rulebook
  scope s := (s.convictedOfListed = true ∧ s.rehabilitated = false) ∨ s.proceedingsForListed = true ∨ s.inRegister = true
  deontic := .duty fun _ c => c ≠ .appoint

/-- An employee with the mentor's exam served a prison sentence for forging a public document; the conviction is not
yet erased, and no security measure or law bars the work. -/
def witness : Choice :=
  { employed := true, examPassed := true, convictedOfListed := true, proceedingsForListed := false, inRegister := false,
    prisonOver := true, rehabilitated := false, securityMeasure := false, consequenceByLaw := false }

/-- The witness meets the law's two conditions and nothing set by law or court bars the person, so the employer may
appoint; the rulebook forbids it for the conviction. A bylaw against a law is never settled. -/
theorem conflict : GenuineConflict mayAppoint mustNotAppoint :=
  ⟨witness, ⟨⟨by simp [mayAppoint, witness], by simp [mayAppoint, lawfulLimits, witness]⟩,
      Norm.applies_of_no_exceptions rfl (Or.inl (by decide)), .appoint, rfl, fun h => h rfl⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same collision with the right the Criminal Code itself gives after the sentence (čl. 89 st. 4). -/
theorem conflict_after_sentence : GenuineConflict enjoysRights mustNotAppoint :=
  ⟨witness, ⟨⟨by simp [enjoysRights, witness], by simp [enjoysRights, lawfulLimits, witness]⟩,
      Norm.applies_of_no_exceptions rfl (Or.inl (by decide)), .appoint, rfl, fun h => h rfl⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: had a law set the bar as a consequence of the conviction, there would be no conflict. -/
theorem no_conflict_if_by_law (s : Choice) (h : s.consequenceByLaw = true) :
    ¬ GenuineConflictAt mayAppoint mustNotAppoint s :=
  not_genuine_of_defeated (Or.inl ⟨{ source := kz "čl. 86 st. 3", holds := fun s => s.consequenceByLaw = true },
    by simp [mayAppoint, lawfulLimits], h⟩)

end BihLaw.Findings.Bih3500CrossCheck
