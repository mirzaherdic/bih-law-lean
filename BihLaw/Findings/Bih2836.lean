import BihLaw.Defeasible

/-!
# BIH-2836: catching game with nets, traps and stupefying means approved by the minister (FBiH Zakon o lovstvu čl. 59) vs the ban on means of catching wild animals (FBiH Zakon o zaštiti prirode čl. 119 st. 2)

Formalized in MH-2007 from the texts in corpus/ (amendments applied).

Modelling choices.
* **The permission** is the approval of čl. 59, an exception from the hunting law's own ban (čl. 57 st. 1 al. 2, 4). It says 'može odobriti … hvatanje', so it grants the
  catching and does not only lift that ban. The hunting law is of 4/06 (1. 2. 2006, in force on the eighth day, 9. 2. 2006); 8/10 and 81/14 left čl. 57 and 59 alone.
* **The list and the class.** Čl. 59 also covers nets for mammals and stupefying means that are no bait; the list has only 'mreže za hvatanje ptica' and 'omamljujući
  mamci'. Whether 'zamke' includes 'klopke' is open (the hunting law names both, čl. 57 st. 1 al. 2); here it does, in favour of the ban. By the list, čl. 59
  compared whole crosses with the ban and the later ban prevails (`settled_by_list_whole`); its stupefying baits compared alone are the special and earlier rule
  (`genuine_by_list_baits_alone`).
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

namespace BihLaw.Findings.Bih2836

open BihLaw

inductive Means where
  | trap
  | birdNet
  | mammalNet
  | stupefyingBait
  /-- A stupefying means that is no bait, such as a dart. -/
  | dart
  | rifle
  deriving DecidableEq, Repr

/-- The user of a hunting ground catches or kills an animal. -/
structure Case where
  /-- An animal of a wild species (nature law čl. 70); all game is (hunting law čl. 2 st. 2). -/
  wild : Bool
  /-- 'Divljač' of hunting law čl. 13. -/
  game : Bool
  means : Means
  /-- Science, breeding, moving to another hunting ground, a zoo, or export. -/
  purpose : Bool
  /-- The federal minister approved the catching to this user. -/
  approved : Bool
  /-- It averts an immediate danger to life, health or property. -/
  averts : Bool
  deriving Repr

inductive Act where
  | useMeans
  | refrain
  deriving DecidableEq, Repr

/-- Hunting law čl. 59: 'Izuzetno od odredbe člana 57. stav 1. al. 2. i 4., federalni ministar može odobriti korisniku lovišta hvatanje divljači mrežama,
klopkama i omamljujućim sredstvima, ali samo u naučne svrhe, za umjetni uzgoj, preseljenje u druga lovišta, kao i za potrebe zooloških vrtova i izvoz.'

Conditions encoded: game, one of these means, one of the purposes, the approval. -/
def special : Norm Case Act :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o lovstvu"
                gazette := "Službene novine Federacije BiH 4/06, 8/10, 81/14", article := "čl. 59" }
    enacted := 20060209
    scope := fun s => s.wild = true ∧ s.means ≠ .rifle ∧ s.game = true ∧ s.purpose = true ∧ s.approved = true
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

/-- 'zamke; … otrovi i otrovni ili omamljujući mamci; … mreže za hvatanje ptica'. -/
def listed : Means → Bool
  | .trap | .birdNet | .stupefyingBait => true
  | _ => false

/-- The ban as reaching the listed means, and others with the effect. -/
def natureByList : Norm Case Act := { nature with scope := fun s => s.wild = true ∧ (listed s.means = true ∨ serious.Holds s) }

/-- The ban as reaching only means with the effect. -/
def natureByEffect : Norm Case Act := { nature with scope := fun s => s.wild = true ∧ serious.Holds s }

/-- The ban with čl. 119 st. 1 read as leaving approved uses to the special law. -/
def natureReferred : Norm Case Act :=
  { nature with exceptions := [danger7, { source := { natureSrc with article := "čl. 119 st. 1" }, holds := special.scope }] }

/-- With the minister's approval, the user catches wild boar with stupefying bait to move them to another hunting ground. -/
def witness : Case :=
  { wild := true, game := true, means := .stupefyingBait, purpose := true, approved := true, averts := false }

theorem special_applies : special.applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, rfl, rfl⟩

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

/-- **The conflict**, by the words of the ban. The approved catching of wild boar with stupefying bait falls under both articles. -/
theorem conflict : GenuineConflict special nature :=
  ⟨witness, ⟨special_applies, ⟨rfl, not_averting⟩, .useMeans, rfl, fun h => h rfl⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => h.1, { witness with approved := false }, rfl, fun h => Bool.noConfusion h.2.2.2.2⟩
      (later _ rfl rfl)⟩

/-- Control: by the list, čl. 59 as a whole is not narrower (a net for hares), as soon as one such use lacks the effect; the later ban prevails. -/
theorem settled_by_list_whole (h : ¬ serious.Holds { witness with means := .mammalNet }) : Settled natureByList special :=
  settled_if_crossing (later _ rfl rfl) (fun _ h => h)
    ⟨_, ⟨rfl, by decide, rfl, rfl, rfl⟩, fun x => x.2.elim (fun y => Bool.noConfusion y) h⟩

/-- Čl. 59 for stupefying baits alone. -/
def baitsAlone : Norm Case Act := { special with scope := fun s => special.scope s ∧ s.means = .stupefyingBait }

/-- Control: by the list, čl. 59 on stupefying baits alone is the special and earlier rule, and the conflict is genuine. -/
theorem genuine_by_list_baits_alone : GenuineConflict baitsAlone natureByList :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨special_applies.1, rfl⟩, ⟨⟨rfl, Or.inl rfl⟩, not_averting⟩, .useMeans, rfl, fun h => h rfl⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => ⟨h.1.1, Or.inl (by rw [h.2]; rfl)⟩, { witness with approved := false }, ⟨rfl, Or.inl rfl⟩,
        fun h => Bool.noConfusion h.1.2.2.2.2⟩
      (later _ rfl rfl)⟩

/-- Control: if only means with the effect are banned, and some approved use has no such effect, the conditions cross and the later ban prevails. Where
the use has no such effect nothing collides at all. -/
theorem settled_if_effect (h : ∃ s, special.scope s ∧ ¬ serious.Holds s) : Settled natureByEffect special :=
  settled_if_crossing (later _ rfl rfl) (fun _ h => h) (h.imp fun _ h => ⟨h.1, fun x => h.2 x.2⟩)

/-- Control: nothing collides if čl. 119 st. 1 leaves the approved use to the special law. -/
theorem no_collision_if_referred (s : Case) : ¬ Collide special natureReferred s :=
  fun h => h.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_cons_self ..)) h.1.1

end BihLaw.Findings.Bih2836
