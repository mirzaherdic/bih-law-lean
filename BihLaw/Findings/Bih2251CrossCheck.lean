import BihLaw.Defeasible

/-!
# BIH-2251, blind cross-check (MH-1968)

Independent second formalization, from the claim and the corpus text only. Čl. 387 st. 1 (careless work in service) and st. 2, its graver
form, name the same result, 'teško povrijeđeno pravo drugog', in different bands. St. 2 adds something only to the other result: damage over
10.000 KM instead of 1.000 KM. The two results are different facts joined by 'ili', so each is compared by itself. Čl. 49 st. 1 binds the
court to 'granicama koje su zakonom propisane za to krivično djelo'. Mitigation (čl. 50, 51) lowers floors only and is not needed: the
witness sentence breaks a ceiling.
-/

namespace BihLaw.Findings.Bih2251CrossCheck

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- What the official or responsible person did and what came of it. -/
structure Situation where
  /-- 'Službena ili odgovorna osoba u Federaciji' (čl. 2 st. 3 and 6) -/
  officialOrResponsible : Bool
  /-- 'u vršenju dužnosti' -/
  performingDuty : Bool
  /-- 'povredom zakona, drugog propisa ili općeg akta' -/
  breaksRule : Bool
  /-- 'propuštanjem dužnosti nadzora' -/
  omitsSupervision : Bool
  /-- a right of another was violated because of it ('zbog toga') -/
  rightViolated : Bool
  /-- 'imovinska šteta' that came because of it, in KM -/
  damage : Nat

/-- Whether the conduct was plainly careless is for the court. -/
def careless : OpenTerm Situation where
  term := "očito nesavjesno"
  source := kz "čl. 387 st. 1"
  decidedBy := "the criminal court"
  why := "the law gives no measure of plain carelessness"

/-- Whether the violation is grave is for the court. Both paragraphs use the same words, so one term serves both. -/
def grave : OpenTerm Situation where
  term := "teško povrijeđeno"
  source := kz "čl. 387 st. 1, st. 2"
  decidedBy := "the criminal court"
  why := "the law does not say when the violation of a right is grave"

/-- The conduct of st. 1, which st. 2 takes over with 'krivičnim djelom iz stava 1. ovog člana'. -/
def CarelessWork (s : Situation) : Prop :=
  s.officialOrResponsible = true ∧ s.performingDuty = true ∧ (s.breaksRule = true ∨ s.omitsSupervision = true) ∧
    careless.Holds s

/-- 'pravo drugog bude teško povrijeđeno' (st. 1), 'teško povrijeđeno pravo drugog' (st. 2) -/
def GraveViolation (s : Situation) : Prop := s.rightViolated = true ∧ grave.Holds s

/-- St. 1: 'kaznom zatvora od tri mjeseca do pet godina'; prison in months. -/
def BasicBand (m : Nat) : Prop := 3 ≤ m ∧ m ≤ 60

/-- St. 2: 'kaznom zatvora od jedne do deset godina'. -/
def GraverBand (m : Nat) : Prop := 12 ≤ m ∧ m ≤ 120

/-- Čl. 387 st. 1, first result: 'Službena ili odgovorna osoba … koja povredom zakona, drugog propisa ili općeg akta ili propuštanjem dužnosti
nadzora, očito nesavjesno postupi u vršenju dužnosti, pa zbog toga pravo drugog bude teško povrijeđeno'. -/
def basic : Norm Situation Nat where
  source := kz "čl. 387 st. 1, čl. 49 st. 1"
  scope s := CarelessWork s ∧ GraveViolation s
  deontic := .duty fun _ m => BasicBand m

/-- Čl. 387 st. 2, first result: 'Ako je krivičnim djelom iz stava 1. ovog člana teško povrijeđeno pravo drugog'. The offence of st. 1 is
already complete with the grave violation, so the reference adds the conduct and nothing more. -/
def graver : Norm Situation Nat where
  source := kz "čl. 387 st. 2, čl. 49 st. 1"
  scope s := CarelessWork s ∧ GraveViolation s
  deontic := .permission fun _ m => GraverBand m

/-- An official of a registry breaks the rules on delivery, and a party loses its right of appeal for good. There is no damage in money. -/
def witness : Situation :=
  { officialOrResponsible := true, performingDuty := true, breaksRule := true, omitsSupervision := false
    rightViolated := true, damage := 0 }

/-- The conditions are the same and one act holds both paragraphs, with no clause on priority. -/
theorem unsettled : ¬ Settled graver basic ∧ ¬ Settled basic graver :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- An official plainly careless in service breaks a rule and so gravely violates another's right. Both paragraphs name that result. Six
years of prison lie in the band of st. 2 and above the ceiling of st. 1. It rests on the court finding the conduct plainly careless and the
violation grave; the same finding serves both paragraphs. -/
theorem conflict (h : Determined [careless, grave] witness) : GenuineConflict graver basic := by
  have hs : CarelessWork witness ∧ GraveViolation witness :=
    ⟨⟨rfl, rfl, Or.inl rfl, h careless (by simp)⟩, rfl, h grave (by simp)⟩
  exact ⟨witness, ⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl hs, 72,
    by simp [GraverBand], by simp [BasicBand]⟩, unsettled⟩

/-- St. 1 with both results. -/
def basicWhole : Norm Situation Nat :=
  { basic with scope := fun s => CarelessWork s ∧ (GraveViolation s ∨ 1000 < s.damage) }

/-- St. 2 with both results. -/
def graverWhole : Norm Situation Nat :=
  { graver with scope := fun s => CarelessWork s ∧ (GraveViolation s ∨ 10000 < s.damage) }

/-- Control, the reading not taken: with the two results compared as one condition, st. 2 is narrower (it leaves out damage between 1.000
and 10.000 KM) and prevails. That narrowness comes from the damage alone; for the grave violation st. 2 asks nothing that st. 1 does not,
and the words of st. 1 on it would never apply. -/
theorem settled_if_results_compared_whole (t : Situation) (hc : CarelessWork t) (hr : t.rightViolated = false)
    (hd : t.damage = 5000) : Settled graverWhole basicWhole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun s ⟨h, hres⟩ => ⟨h, hres.imp id (fun hd => Nat.lt_trans (by decide) hd)⟩,
     t, ⟨hc, Or.inr (by rw [hd]; decide)⟩,
     fun ⟨_, hres⟩ => hres.elim (fun hg => by simp [GraveViolation, hr] at hg) (fun hd' => by rw [hd] at hd'; exact absurd hd' (by decide))⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2251CrossCheck
