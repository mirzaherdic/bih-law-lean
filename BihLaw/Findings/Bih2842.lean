import BihLaw.Defeasible

/-!
# BIH-2842: electric fishing with the ministry's permit (FBiH Zakon o slatkovodnom ribarstvu čl. 32) vs the ban on electric killing or stunning devices (FBiH Zakon o zaštiti prirode čl. 119 st. 2)

Formalized in MH-2007 from the texts in corpus/ (amendments applied).

Modelling choices.
* **The permission.** 'Može se obavljati' in three cases 'na osnovu dozvole koju izdaje Federalno ministarstvo'; the words on the permit stand in the third item, and are read
  here as a condition of all three (čl. 33 speaks of 'korisnici dozvola za … elektroribolov'). The fishing law is of 64/04 (20. 11. 2004, in force on
  the eighth day, 28. 11. 2004); 10/25 left čl. 32 alone.
* **Fish are wild animals**: čl. 70 counts all 'slobodnoživećih životinja', čl. 8 counts 'ribolov' as 'hvatanje', and čl. 119 st. 1 names 'ribolovne vrste'.
* **The list** names 'električne ubojite ili omamljujuće naprave', so by the words and by the list the result is the same (`genuine_by_list`).
* **What čl. 119 st. 2 bans** (read alike in BIH-2836, 2837 and 2842): 'Zabranjena je upotreba svih sredstava za hvatanje i ubijanje divljih vrsta životinja te
  upotreba svih sredstava koja mogu prouzrokovati lokalno nestajanje ili ozbiljno uznemiravanje populacije tih vrsta, a posebno: …'. Three readings:
  by the words of the first limb, every means of catching and killing (`nature`); the means listed, and those with the effect (`natureByList`); only means with
  the effect, the list being examples (`natureByEffect`). The words alone would also ban the ordinary hunting rifle, though the same act lets wild animals be hunted
  (čl. 75 st. 1, čl. 93), so they can hardly be meant so widely. No provision chooses between the other two.
* **'Posebnih propisa'** (čl. 119 st. 1: 'Populacije zaštićenih lovnih i ribolovnih vrsta/podvrsta iskorištavaju se i štite prema odredbama ovog Zakona i posebnih
  propisa'): 'i' puts both laws side by side and names no order between them, so it is no clause of priority. Read as leaving the means to the special
  law, nothing collides (`no_collision_if_referred`).
* **Dates.** Čl. 119 is of 66/13 (28. 8. 2013, in force on the eighth day, 5. 9. 2013); 10/25 left it alone.
-/

namespace BihLaw.Findings.Bih2842

open BihLaw

inductive Means where
  | electric
  | rod
  deriving DecidableEq, Repr

/-- Someone catches an animal. -/
structure Case where
  /-- An animal of a wild species (nature law čl. 70), fish living free among them. -/
  wild : Bool
  fish : Bool
  /-- On a fishing area ('na ribolovnom području'). -/
  fishingArea : Bool
  means : Means
  /-- Catching for restocking, removing less valuable species, or a survey of the stock. -/
  purpose : Bool
  /-- The Federal ministry's permit. -/
  approved : Bool
  /-- Done by persons trained for it (čl. 32 st. 2). -/
  trained : Bool
  /-- It averts an immediate danger to life, health or property (nature law čl. 7). -/
  averts : Bool
  deriving Repr

inductive Act where
  | useMeans
  | refrain
  deriving DecidableEq, Repr

/-- Fishing law čl. 32 st. 1: 'Ribolov pomoću električne struje … na ribolovnom području može se obavljati u slučaju: izlovljavanja riba radi poribljavanja; uklanjanja manje
vrijednih vrsta riba; sagledavanja stanja ribljeg fonda, a na osnovu dozvole koju izdaje Federalno ministarstvo.' St. 2: 'Elektroribolov mogu vršiti samo lica koja su
stručno osposobljena za tu vrstu ribolova.'

Conditions encoded: wild fish, electricity, a fishing area, one of the purposes, the permit, trained persons. -/
def special : Norm Case Act :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o slatkovodnom ribarstvu"
                gazette := "Službene novine Federacije BiH 64/04, 27/10, 10/25", article := "čl. 32 st. 1, 2" }
    enacted := 20041128
    scope := fun s => s.wild = true ∧ s.means = .electric ∧ s.fish = true ∧ s.fishingArea = true ∧ s.purpose = true ∧ s.trained = true ∧ s.approved = true
    deontic := .permission fun _ c => c = .useMeans }

def natureSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti prirode"
    gazette := "Službene novine Federacije BiH 66/13, 10/25", article := "čl. 119 st. 2" }

/-- The effect the second limb asks for. -/
def serious : OpenTerm Case :=
  { term := "mogu prouzrokovati lokalno nestajanje ili ozbiljno uznemiravanje populacije tih vrsta"
    source := natureSrc
    decidedBy := "the nature protection inspector or the misdemeanour court"
    why := "the law gives no measure; it depends on the means, the place and the species" }

/-- Čl. 7 st. 1: 'Odredbe ovoga Zakona ne primjenjuju se u slučaju odvračanja neposredne opasnosti za život ili zdravlje ljudi ili imovinu …'. -/
def danger7 : Exception Case :=
  { source := { natureSrc with article := "čl. 7" }, holds := fun s => s.averts = true }

/-- Čl. 119 st. 2 by the words of its first limb: every means of catching or killing a wild animal. Exception: čl. 7. -/
def nature : Norm Case Act :=
  { source := natureSrc
    enacted := 20130905
    scope := fun s => s.wild = true
    exceptions := [danger7]
    deontic := .duty fun _ c => c ≠ .useMeans }

/-- 'električne ubojite ili omamljujuće naprave'. -/
def listed : Means → Bool
  | .electric => true
  | .rod => false

/-- The ban as reaching the listed means, and others with the effect. -/
def natureByList : Norm Case Act := { nature with scope := fun s => s.wild = true ∧ (listed s.means = true ∨ serious.Holds s) }

/-- The ban as reaching only means with the effect. -/
def natureByEffect : Norm Case Act := { nature with scope := fun s => s.wild = true ∧ serious.Holds s }

/-- The ban with čl. 119 st. 1 read as leaving approved uses to the special law. -/
def natureReferred : Norm Case Act :=
  { nature with exceptions := [danger7, { source := { natureSrc with article := "čl. 119 st. 1" }, holds := special.scope }] }

/-- With the ministry's permit, trained staff stun the fish of a river section with electricity to count them. -/
def witness : Case :=
  { wild := true, fish := true, fishingArea := true, means := .electric, purpose := true, approved := true, trained := true, averts := false }

theorem special_applies : special.applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

theorem not_averting : ∀ e ∈ nature.exceptions, ¬ e.holds witness := by
  intro e he
  simp only [nature, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact Bool.noConfusion

/-- The special law is earlier and narrower, the nature law later and wider: the two rules point opposite ways. -/
theorem later (n : Norm Case Act) (hs : n.source = natureSrc) (he : n.enacted = 20130905) : PrevailsBy .posterior n special := by
  refine ⟨?_, ?_, ?_, by decide, ?_⟩
  · show n.source.jurisdiction = _; rw [hs]; rfl
  · show n.source.rank = _; rw [hs]; rfl
  · rw [hs]; decide
  · rw [he]; decide

/-- *Lex posterior* settles the pair for a ban whose conditions cross with those of the permission. -/
theorem settled_if_crossing {n : Norm Case Act} (hp : PrevailsBy .posterior n special) (hy : ∀ x, ¬ n.yields x)
    (hc : ∃ s, special.scope s ∧ ¬ n.scope s) : Settled n special := by
  obtain ⟨s, h1, h2⟩ := hc
  refine ⟨⟨.posterior, rfl, hp⟩, fun β p => ?_⟩
  cases β with
  | specialis => exact not_moreSpecific_of h1 h2 p.2.2
  | posterior => exact Nat.lt_asymm p.2.2.2.2 hp.2.2.2.2
  | superior =>
    rcases p.1 with ⟨_, p⟩ | ⟨p, _⟩ | p
    · rw [show n.source.rank = Rank.law from hp.2.1] at p; exact absurd p (by decide)
    · exact absurd p (by decide)
    · exact p
  | express =>
    rcases p with p | p
    · exact hy _ p
    · exact p.1

/-- **The conflict**, by the words of the ban. A permitted electric survey of fish falls under both articles. -/
theorem conflict : GenuineConflict special nature :=
  ⟨witness, ⟨special_applies, ⟨rfl, not_averting⟩, .useMeans, rfl, fun h => h rfl⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => h.1, { witness with approved := false }, rfl, fun h => Bool.noConfusion h.2.2.2.2.2.2⟩
      (later _ rfl rfl)⟩

/-- Control: the same if the ban reaches the listed means. -/
theorem genuine_by_list : GenuineConflict special natureByList :=
  ⟨witness, ⟨special_applies, ⟨⟨rfl, Or.inl rfl⟩, not_averting⟩, .useMeans, rfl, fun h => h rfl⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => ⟨h.1, Or.inl (by rw [h.2.1]; rfl)⟩, { witness with approved := false }, ⟨rfl, Or.inl rfl⟩, fun h => Bool.noConfusion h.2.2.2.2.2.2⟩
      (later _ rfl rfl)⟩

/-- Control: if only means with the effect are banned, and some approved use has no such effect, the conditions cross and the later ban prevails. Where
the use has no such effect nothing collides at all. -/
theorem settled_if_effect (h : ∃ s, special.scope s ∧ ¬ serious.Holds s) : Settled natureByEffect special :=
  settled_if_crossing (later _ rfl rfl) (fun _ h => h) (h.imp fun _ h => ⟨h.1, fun x => h.2 x.2⟩)

/-- Control: nothing collides if čl. 119 st. 1 leaves the approved use to the special law. -/
theorem no_collision_if_referred (s : Case) : ¬ Collide special natureReferred s :=
  fun h => h.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_cons_self ..)) h.1.1

end BihLaw.Findings.Bih2842
