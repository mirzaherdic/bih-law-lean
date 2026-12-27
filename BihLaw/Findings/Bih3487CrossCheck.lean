import BihLaw.Patterns.Numeric

/-!
# BIH-3487, second formalization (cross-check, MH-2547)

RS Krivični zakonik čl. 149 st. 3 with st. 2 (torture by an official: one to ten years) against čl. 328 st. 2 with st. 1
(extorting a statement with severe violence: one to eight years). Written from the articles alone.
-/

namespace BihLaw.Findings.Bih3487CrossCheck

/-- The code as consolidated in `corpus/rs/krivicni-zakonik-republike-srpske`. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs
    rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article := article }

/-- The principal penalty the court imposes for the act, sentenced as one offence. Čl. 52 st. 1: 'Sud će učiniocu krivičnog
djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'. Čl. 44 st. 4: only one principal penalty.
Mitigation (čl. 53, 54) only goes below the range, so it plays no part in a clash at the upper limit. -/
inductive Penalty where
  | fine
  | prison (months : Nat)

/-- What the perpetrator did to the victim. -/
structure Treatment where
  /-- čl. 149 st. 2 'primjenom sile, prijetnje ili na drugi nedozvoljen način'; čl. 328 st. 1 'silu, prijetnju ili drugo
  nedopušteno sredstvo ili nedopušten način' -/
  forceThreatOrUnlawfulMeans : Bool
  /-- čl. 149 st. 2 'drugome nanese' bol ili patnje -/
  inflictsPainOrSuffering : Bool

/-- What the perpetrator wants. -/
inductive Aim where
  /-- 'priznanje, iskaz ili obavještenje' (čl. 149 st. 2), each also an 'iskaz ili neka druga izjava' (čl. 328 st. 1) -/
  | confessionTestimonyOrInformation
  /-- another declaration (čl. 328 st. 1 'neku drugu izjavu'), e.g. the withdrawal of a complaint -/
  | otherDeclaration
  /-- čl. 149 st. 2 'da se on ili neko drugo lice zastraši ili nezakonito kazni', or a reason of discrimination -/
  | intimidatePunishOrDiscriminate
  deriving DecidableEq

structure Case where
  /-- čl. 123 st. 1 tač. 3 -/
  official : Bool
  /-- 'u vršenju službe', in both articles -/
  inService : Bool
  treatment : Treatment
  aim : Aim
  /-- The victim is a suspect or accused in criminal proceedings (čl. 328 st. 2, second alternative). -/
  suspectOrAccused : Bool
  /-- čl. 328 st. 2 'usljed iznuđenog iskaza nastupile' posljedice -/
  consequencesOfStatement : Bool

/-- Čl. 149 st. 2: 'veliku bol ili teške patnje'. -/
def greatPain : OpenTerm Treatment :=
  { term := "veliku bol ili teške patnje"
    source := kz "čl. 149 st. 2"
    decidedBy := "the criminal court"
    why := "the code sets no measure of pain or suffering" }

/-- Čl. 328 st. 2: 'praćeno teškim nasiljem'. -/
def severeViolence : OpenTerm Treatment :=
  { term := "teškim nasiljem"
    source := kz "čl. 328 st. 2"
    decidedBy := "the criminal court"
    why := "the code does not define when violence is severe" }

/-- Čl. 328 st. 2, second alternative; the theorem does not use it. -/
def graveConsequences : OpenTerm Case :=
  { term := "naročito teške posljedice"
    source := kz "čl. 328 st. 2"
    decidedBy := "the criminal court"
    why := "the code does not define when consequences are particularly grave" }

/-- Čl. 149 st. 3: 'Ako djelo iz st. 1. i 2. ovog člana učini službeno lice u vršenju službe, kazniće se … za djelo iz stava 2.
ovog člana … kaznom zatvora od jedne do deset godina', with st. 2: 'Ko primjenom sile, prijetnje ili na drugi nedozvoljen način
drugome nanese veliku bol ili teške patnje sa ciljem da od njega ili nekog drugog lica dobije priznanje, iskaz ili
obavještenje, ili da se on ili neko drugo lice zastraši ili nezakonito kazni ili to učini iz bilo kojeg drugog razloga
zasnovanog na bilo kom obliku diskriminacije'. Any sentence in the range is open to the court (čl. 52 st. 1). -/
def torture : Norm Case Penalty :=
  { source := kz "čl. 149 st. 3"
    scope := fun s => s.official = true ∧ s.inService = true ∧ s.treatment.forceThreatOrUnlawfulMeans = true ∧
      s.treatment.inflictsPainOrSuffering = true ∧ greatPain.Holds s.treatment ∧
      (s.aim = .confessionTestimonyOrInformation ∨ s.aim = .intimidatePunishOrDiscriminate)
    deontic := .permission fun _ c => ∃ m, c = .prison m ∧ 12 ≤ m ∧ m ≤ 120 }

/-- Čl. 328 st. 2: 'Ako je iznuđivanje iskaza ili izjave praćeno teškim nasiljem ili ako su usljed iznuđenog iskaza nastupile
naročito teške posljedice za osumnjičenog, odnosno optuženog u krivičnom postupku, učinilac će se kazniti kaznom zatvora od jedne
do osam godina', with st. 1: 'Službeno lice koje u vršenju službe upotrijebi silu, prijetnju ili drugo nedopušteno sredstvo ili
nedopušten način u namjeri da iznudi iskaz ili neku drugu izjavu od osumnjičenog, odnosno optuženog, svjedoka, vještaka ili
drugog lica'. The duty is the upper limit; the lower one is the same in both articles. -/
def extortion : Norm Case Penalty :=
  { source := kz "čl. 328 st. 2"
    scope := fun s => s.official = true ∧ s.inService = true ∧ s.treatment.forceThreatOrUnlawfulMeans = true ∧
      (s.aim = .confessionTestimonyOrInformation ∨ s.aim = .otherDeclaration) ∧
      (severeViolence.Holds s.treatment ∨
        (s.suspectOrAccused = true ∧ s.consequencesOfStatement = true ∧ graveConsequences.Holds s))
    deontic := .duty fun _ c => ∃ m, c = .prison m ∧ m ≤ 96 }

def beating : Treatment := { forceThreatOrUnlawfulMeans := true, inflictsPainOrSuffering := true }

/-- A police officer on duty beats a suspect to make them confess. -/
def witness : Case :=
  { official := true, inService := true, treatment := beating, aim := .confessionTestimonyOrInformation,
    suspectOrAccused := true, consequencesOfStatement := false }

/-- If the court finds the pain great and the violence severe, čl. 149 st. 3 allows nine years and čl. 328 st. 2 does not.
The conditions cross: the same beating as a punishment is only torture; to obtain the withdrawal of a complaint, only
extortion of a declaration. -/
theorem conflict (h : Determined [greatPain, severeViolence] beating) : GenuineConflict torture extortion := by
  have h1 := h greatPain (by simp)
  have h2 := h severeViolence (by simp)
  refine Patterns.genuine_of_one_act (s := witness)
    (t₁ := { witness with aim := .intimidatePunishOrDiscriminate }) (t₂ := { witness with aim := .otherDeclaration })
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, h1, Or.inl rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inl rfl, Or.inl h2⟩,
      .prison 108, ⟨108, rfl, by decide, by decide⟩, ?_⟩
    rfl ⟨rfl, rfl, rfl, rfl, h1, Or.inr rfl⟩ ?_ ⟨rfl, rfl, rfl, Or.inr rfl, Or.inl h2⟩ ?_
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro ⟨m, hm, hle⟩; cases hm; exact absurd hle (by decide)
  · intro hs; exact absurd hs.2.2.2.1 (by decide)
  · intro hs; exact absurd hs.2.2.2.2.2 (by decide)

end BihLaw.Findings.Bih3487CrossCheck
