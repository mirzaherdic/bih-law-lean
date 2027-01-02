import BihLaw.Defeasible

/-!
# BIH-4239, cross-check (MH-3946)

Second formalization, written without reading `BihLaw.Findings.Bih4239` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-3946 and the texts in `corpus/`.

**House rules of the prison in Sarajevo, čl. 8 st. 2**: "Odmah po upućivanju u prijemnu prostoriju osuđena osoba će se
ošišati, obrijati, okupati i presvući u propisanu odjeću i obuću …" No exception, also not for health or faith.

**FBiH law on the execution of sanctions, čl. 41 st. 2**: "Iz zdravstvenih razloga, a u cilju očuvanja samopoštovanja,
osuđenim osobama treba omogućiti njegovanje normalne brade i kose, a muškarcima redovito brijanje."

**Readings.**
- "Iz zdravstvenih razloga, a u cilju …" gives the reason and the aim of the duty. It could also be a condition (only who
  has a health reason). The witness has one, so the result does not depend on it (`conflict_if_health_is_condition`).
- "Omogućiti njegovanje normalne brade": whoever has a normal beard must be let go on grooming it, so the prison may not
  take it off. Čl. 39 st. 1 of the same house rules knows prisoners "koje nose bradu i dužu kosu". The other reading, that
  only means for grooming are owed, is a control.
- "Normalne" is open: no article says which beard is normal.
-/

namespace BihLaw.Findings.Bih4239CrossCheck

open BihLaw

/-- A convicted person just sent to the reception room, and the person's wish. -/
structure Situation where
  /-- "odmah po upućivanju u prijemnu prostoriju" -/
  inReception : Bool
  /-- has a beard -/
  beard : Bool
  /-- wants to keep it: the law enables, it does not compel -/
  wantsToKeep : Bool
  /-- shaving would harm the person's health -/
  healthReason : Bool

/-- What the prison does on admission. -/
structure Conduct where
  cutsHair : Bool
  shaves : Bool
  /-- gives water, tools, time for grooming -/
  givesMeans : Bool

def houseSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo"
    gazette := "not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024"
    article := "čl. 8 st. 2" }

def lawSource : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24"
    article := "čl. 41 st. 2" }

/-- `Holds`: the person's beard is a normal one. -/
def normal : OpenTerm Situation :=
  { term := "normalne brade i kose", source := lawSource
    decidedBy := "the prison, on a complaint the Federal Ministry (čl. 92 st. 2)"
    why := "the law does not say which beard or hair is normal" }

/-- Everyone in the reception room has the hair cut and is shaved. -/
def cutAndShave : Norm Situation Conduct :=
  { source := houseSource
    scope := fun s => s.inReception = true
    deontic := .duty fun _ c => c.cutsHair = true ∧ c.shaves = true }

/-- A normal beard whose owner wants it is left, and the means to groom it are given. The law has no exception for the
reception room. -/
def letKeep : Norm Situation Conduct :=
  { source := lawSource
    scope := fun s => s.beard = true ∧ s.wantsToKeep = true ∧ normal.Holds s
    deontic := .duty fun _ c => c.shaves = false ∧ c.givesMeans = true }

/-- A prisoner on the day of admission with a beard, kept because shaving harms the skin. -/
def witness : Situation := { inReception := true, beard := true, wantsToKeep := true, healthReason := true }

/-- **The conflict**, if the beard is a normal one: the witness is in the reception room (čl. 8 st. 2) and has a beard the
person wants to go on grooming (čl. 41 st. 2). The prison must shave and must not. The house rules are a bylaw, so
nothing reconciles. -/
theorem conflict (h : Determined [normal] witness) : GenuineConflict cutAndShave letKeep := by
  refine ⟨witness, ⟨⟨rfl, by simp [cutAndShave]⟩,
    ⟨⟨rfl, rfl, h normal (List.mem_singleton.2 rfl)⟩, by simp [letKeep]⟩, ?_⟩, ?_⟩
  · intro c hc
    have h1 := hc.1.2
    have h2 := hc.2.1
    rw [h1] at h2
    cases h2
  · exact unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law's duty if "iz zdravstvenih razloga" is a condition. -/
def letKeepForHealth : Norm Situation Conduct :=
  { letKeep with scope := fun s => letKeep.scope s ∧ s.healthReason = true }

theorem conflict_if_health_is_condition (h : Determined [normal] witness) :
    GenuineConflict cutAndShave letKeepForHealth := by
  refine ⟨witness, ⟨⟨rfl, by simp [cutAndShave]⟩,
    ⟨⟨⟨rfl, rfl, h normal (List.mem_singleton.2 rfl)⟩, rfl⟩, by simp [letKeepForHealth, letKeep]⟩, ?_⟩, ?_⟩
  · intro c hc
    have h1 := hc.1.2
    have h2 := hc.2.1
    rw [h1] at h2
    cases h2
  · exact unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Control: if čl. 41 st. 2 owes only the means of grooming, both are honoured by shaving and giving the means. -/
def onlyMeans : Norm Situation Conduct :=
  { letKeep with deontic := .duty fun _ c => c.givesMeans = true }

theorem no_conflict_if_only_means : ¬ GenuineConflict cutAndShave onlyMeans := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h ⟨true, true, true⟩ ⟨⟨rfl, rfl⟩, rfl⟩

end BihLaw.Findings.Bih4239CrossCheck
