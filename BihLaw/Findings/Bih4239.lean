import BihLaw.Defeasible

/-!
# BIH-4239: a new prisoner's face is shaved on admission (house rules of the prison in Sarajevo čl. 8 st. 2) vs prisoners are to be let keep a normal beard and hair (FBiH law on the execution of criminal sanctions čl. 41 st. 2)

Formalized in MH-3684.

House rules of 4. 10. 2024:
* čl. 8 st. 2: 'Odmah po upućivanju u prijemnu prostoriju osuđena osoba će se ošišati, obrijati, okupati i presvući u propisanu odjeću i obuću, a ako zadržava
  svoju odjeću, ta odjeća se mora odmah dezinfikovati.'
* čl. 39 st. 1: 'Osuđene osobe dužne su da se redovno šišaju i briju, a osuđene osobe koje nose bradu i dužu kosu dužne su da ih uredno održavaju.'

Law (44/98 and amendments) čl. 41 st. 2: 'Iz zdravstvenih razloga, a u cilju očuvanja samopoštovanja, osuđenim osobama treba omogućiti njegovanje normalne brade i
kose, a muškarcima redovito brijanje.'

**Readings.**
* **Čl. 8 st. 2 is an order for everyone** ('će se … obrijati'), with one exception, for the prisoner's own clothes. The other reading: čl. 39 st. 1 of the same house
  rules knows prisoners who wear a beard, so čl. 8 st. 2 shaves only those who shave. Then nothing collides (`no_collision_if_beards_excepted`). No words of čl. 8 say so,
  and čl. 39 speaks of life in the prison, not of admission.
* **'Treba omogućiti' is a duty of the prison.** The law uses 'treba' for the duties of the same chapter, and čl. 42 lets nobody be sent to a prison that does not meet čl. 38 to 41.
* **'Iz zdravstvenih razloga, a u cilju očuvanja samopoštovanja' gives the reasons of the rule**, not a condition: the same words stand before the regular shaving of
  all men. If a health reason were a condition, the conflict would stand for a prisoner who has one (`conflict_if_health_is_a_condition`; so the witness has one).
* **'Normalna' brada** is an open term: the law does not say what is normal.

**Only the beard collides.** A haircut that leaves normal hair keeps both rules (`hair_alone_is_compatible`). The claim names long hair too; the proof does not rest on it.

Čl. 100 st. 1 of the law lets house rules regulate 'bliže' the admission and the hygiene measures. That is no clause to depart from čl. 41.
-/

namespace BihLaw.Findings.Bih4239

open BihLaw

/-- A person serving a prison sentence. -/
structure Prisoner where
  /-- has just been sent to the reception room (house rules čl. 8 st. 2) -/
  justAdmitted : Bool
  wearsBeard : Bool
  /-- wants to keep the beard: 'omogućiti' gives a chance, it forces nobody -/
  wantsToKeepIt : Bool
  /-- a doctor advises against shaving (only for `conflict_if_health_is_a_condition`) -/
  healthReason : Bool
  deriving DecidableEq, Repr

/-- What the reception staff does. -/
structure Treatment where
  shaved : Bool
  hairCut : Bool
  /-- the hair left is normal hair -/
  normalHairLeft : Bool
  deriving DecidableEq, Repr

def houseRules (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo"
    gazette := "not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024", article }

def executionLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24", article }

/-- What beard is 'normalna'. -/
def normalBeard : OpenTerm Prisoner :=
  { term := "normalne brade", source := executionLaw "čl. 41 st. 2"
    decidedBy := "the prison, under the supervision of the Federal Ministry of Justice"
    why := "the law gives no measure of a normal beard" }

/-- House rules čl. 8 st. 2 (quoted above). Condition: just sent to the reception room. -/
def admission : Norm Prisoner Treatment :=
  { source := houseRules "čl. 8 st. 2", enacted := 20241004
    scope := fun p => p.justAdmitted = true
    deontic := .duty fun _ t => t.shaved = true ∧ t.hairCut = true }

/-- Law čl. 41 st. 2 (quoted above), for the beard. Conditions: a prisoner with a normal beard who wants to keep it. `healthNeeded`: a health reason is a
condition. Shaving it off takes the chance to keep it away. -/
def keepBeard (healthNeeded : Bool) : Norm Prisoner Treatment :=
  { source := executionLaw "čl. 41 st. 2", enacted := 19981201
    scope := fun p => p.wearsBeard = true ∧ p.wantsToKeepIt = true ∧ normalBeard.Holds p ∧ (healthNeeded = true → p.healthReason = true)
    deontic := .duty fun _ t => t.shaved = false }

/-- A newly admitted prisoner with a tidy beard, who wants to keep it and whose skin does not bear shaving. -/
def bearded : Prisoner := { justAdmitted := true, wearsBeard := true, wantsToKeepIt := true, healthReason := true }

theorem conflict_of (b : Bool) (h : Determined [normalBeard] bearded) : GenuineConflict admission (keepBeard b) :=
  ⟨bearded, ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h _ (List.mem_singleton.2 rfl), fun _ => rfl⟩,
    fun _ ⟨h₁, h₂⟩ => Bool.noConfusion (h₁.1.symm.trans h₂)⟩,
    unsettled_of_rank_ne (by show Rank.bylaw ≠ Rank.law; decide) (fun h => h) (fun h => h)⟩

/-- A prisoner arrives with a tidy beard and wants to keep it. The house rules have the face shaved at once; the law has the prison let them keep a normal beard. If
the beard is normal, no treatment meets both. A bylaw against its law: no rule reconciles them. -/
theorem conflict (h : Determined [normalBeard] bearded) : GenuineConflict admission (keepBeard false) := conflict_of false h

/-- The law is the norm to apply. -/
theorem law_prevails (h : Determined [normalBeard] bearded) : Prevails (keepBeard false) admission bearded :=
  (superior_beats_posterior (a := keepBeard false) (b := admission) (s := bearded) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h _ (List.mem_singleton.2 rfl), fun _ => rfl⟩) (Norm.applies_of_no_exceptions rfl rfl)).2

/-! ## Controls -/

/-- Also if the law protected only a beard kept for health. -/
theorem conflict_if_health_is_a_condition (h : Determined [normalBeard] bearded) : GenuineConflict admission (keepBeard true) := conflict_of true h

/-- Čl. 8 st. 2 read with čl. 39 st. 1: who wears a beard is not shaved. -/
def admissionSparingBeards : Norm Prisoner Treatment :=
  { admission with exceptions := [{ source := houseRules "čl. 39 st. 1", holds := fun p => p.wearsBeard = true }] }

/-- On that reading nothing collides. -/
theorem no_collision_if_beards_excepted (b : Bool) (p : Prisoner) : ¬ Collide admissionSparingBeards (keepBeard b) p :=
  fun ⟨h₁, h₂, _⟩ => h₁.2 _ (List.mem_singleton.2 rfl) h₂.1.1

/-- Someone who does not want to keep the beard, or has none, meets no conflict. -/
theorem no_collision_if_not_wanted (b : Bool) (p : Prisoner) (h : p.wearsBeard = false ∨ p.wantsToKeepIt = false) :
    ¬ Collide admission (keepBeard b) p := by
  intro ⟨_, h₂, _⟩
  cases h with
  | inl h => exact Bool.noConfusion (h.symm.trans h₂.1.1)
  | inr h => exact Bool.noConfusion (h.symm.trans h₂.1.2.1)

/-- The haircut alone: one treatment does what the house rules order and leaves normal hair. -/
theorem hair_alone_is_compatible : ∃ t : Treatment, (t.shaved = true ∧ t.hairCut = true) ∧ t.normalHairLeft = true :=
  ⟨{ shaved := true, hairCut := true, normalHairLeft := true }, ⟨rfl, rfl⟩, rfl⟩

end BihLaw.Findings.Bih4239
