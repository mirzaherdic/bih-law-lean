import BihLaw.Defeasible

/-!
# BIH-3371: no foreigner may found a political party (state Zakon o strancima čl. 11 st. 1) vs the freedom of association of the Covenant (čl. 22), which the Constitution of BiH secures to all persons without discrimination (čl. II st. 4)

Formalized in MH-2375. The result rests on two open terms and on one reading of the Constitution (`Reading`).

**The law on foreigners** (Službeni glasnik BiH 88/15, 34/21, 63/23), čl. 11 st. 1: 'Strancima je zabranjeno osnivanje političkih stranaka.' Čl. 6 tač. a: 'stranac je lice koje nije državljanin BiH'. No exception, whatever the
party and however long the residence. St. 2 lets foreigners found other associations. Joining a party is not mentioned.

**The Covenant** (unofficial Bosnian translation), čl. 22 st. 1: 'Svako lice ima pravo da se slobodno udruži sa drugim licima'. St. 2: only limits 'predviđenih zakonom a koja su potrebna u demokratskom društvu u interesu …' (listed aims), and
lawful limits on members of the armed forces and the police. English text compared: 'Everyone shall have the right to freedom of association with others'; 'No restrictions … other than those which are prescribed by law and which are
necessary in a democratic society'. The two agree.

**Priority.** Treaty and law are both state norms of rank `law`, and čl. II st. 2 of the Constitution puts only the European Convention and its protocols above the laws. The law on foreigners is later and its ban narrower than
čl. 22, so against the Covenant taken alone the ban is **settled** (`covenant_alone_settled`). What remains is a constitutional norm: čl. II st. 4, 'Uživanje prava i sloboda, predviđenih u ovom članu ili u međunarodnim sporazumima
navedenim u Aneksu I ovog Ustava, osigurano je svim licima u Bosni i Hercegovini bez diskriminacije po bilo kojem osnovu kao što je … nacionalno ili socijalno porijeklo … ili drugi status.' Aneks I tač. 7 names the Covenant.

**The European Convention** is not claimed: its čl. 16 lets states limit the political activity of foreigners notwithstanding čl. 10, 11 and 14. The Covenant and čl. II st. 4 have no such clause.

**Open terms.** (1) Whether treating foreigners and citizens differently here is 'diskriminacija' (a difference with a good reason is generally none). (2) Whether the ban is 'potrebna u demokratskom društvu'. As in BIH-3337, a fixed ban
is presumed neither necessary nor unnecessary: the theorem supposes that for the witness the answer is no.

**`Reading`**. *fullRight*, the reading of the theorem: čl. II st. 4 covers the right as čl. 22 gives it, parties included and to everyone. *conventionMeasure*: it gives foreigners no more than čl. 16 of the Convention leaves them.
*partiesForCitizens*: čl. 22 is read with čl. 25 ('Svaki građanin …'), and parties belong to the rights of citizens. The Human Rights Committee says that aliens benefit from the freedom of association (General Comment 15, para. 7) and calls the
freedom to form political associations an adjunct to čl. 25 (General Comment 25, para. 27); neither says that foreigners may, or may not, found a party.
-/

namespace BihLaw.Findings.Bih3371

open BihLaw

/-- Someone who wants to found an association with others in BiH. -/
structure Founder where
  /-- 'stranac': no citizen of BiH -/
  foreign : Bool
  /-- the association is a political party -/
  party : Bool
  /-- member of the armed forces or the police -/
  forces : Bool
  deriving Repr

/-- Whether the person founds it. -/
abbrev Founds := Bool

/-- How far čl. II st. 4 of the Constitution carries čl. 22 of the Covenant. -/
inductive Reading where
  | fullRight
  | conventionMeasure
  | partiesForCitizens
  deriving Repr, DecidableEq

def lawSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima", gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article := "čl. 11 st. 1" }

def covenantSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima",
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (text read: UN Mission in Kosovo, Bosnian translation)", article }

def constitutionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine",
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09", article }

/-- `Holds`: forbidding this person to found this association is necessary in a democratic society for an aim of čl. 22 st. 2. -/
def necessary : OpenTerm Founder :=
  { term := "potrebna u demokratskom društvu", source := covenantSource "čl. 22 st. 2"
    decidedBy := "the court, in the end the Constitutional Court of BiH"
    why := "the article lists the aims and leaves the weighing of the ban against them to whoever applies it" }

/-- `Holds`: denying this person what others may do is discrimination. -/
def discrimination : OpenTerm Founder :=
  { term := "bez diskriminacije", source := constitutionSource "čl. II st. 4"
    decidedBy := "the court, in the end the Constitutional Court of BiH"
    why := "the text names grounds and does not say when a difference has a sufficient reason" }

/-- Čl. 11 st. 1 (quoted above). Conditions: a foreigner, a political party. Compliant: not founding it. In force on 25 November 2015 (88/15, čl. 146; published 17 November 2015). -/
def ban : Norm Founder Founds :=
  { source := lawSource
    enacted := 20151125
    scope := fun s => s.foreign = true ∧ s.party = true
    deontic := .duty fun _ c => c = false }

/-- Covenant čl. 22 (quoted above), taken alone: every person, any association. Exceptions: a necessary limit; armed forces and police. Date: BiH notified its succession on 1 September 1993. -/
def covenant : Norm Founder Founds :=
  { source := covenantSource "čl. 22"
    enacted := 19930901
    scope := fun _ => True
    exceptions := [
      { source := covenantSource "čl. 22 st. 2", holds := fun s => necessary.Holds s },
      { source := covenantSource "čl. 22 st. 2, second sentence", holds := fun s => s.forces = true }]
    deontic := .permission fun _ c => c = true }

/-- Constitution čl. II st. 4 with Aneks I tač. 7 (quoted above): the freedom of čl. 22 is secured where denying it would be discrimination, within the limits of čl. 22 st. 2. The last two exceptions exist only on the readings not taken. -/
def secured (r : Reading) : Norm Founder Founds :=
  { source := constitutionSource "čl. II st. 4; Aneks I tač. 7"
    enacted := 19951214
    scope := fun s => discrimination.Holds s
    exceptions := [
      { source := covenantSource "čl. 22 st. 2", holds := fun s => necessary.Holds s },
      { source := covenantSource "čl. 22 st. 2, second sentence", holds := fun s => s.forces = true },
      { source := constitutionSource "čl. II st. 2, with Convention čl. 16", holds := fun s => r = .conventionMeasure ∧ s.foreign = true ∧ s.party = true },
      { source := covenantSource "čl. 25", holds := fun s => r = .partiesForCitizens ∧ s.foreign = true ∧ s.party = true }]
    deontic := .permission fun _ c => c = true }

/-- A foreigner who founds a peaceful party with others; no member of the forces. -/
def witness : Founder := { foreign := true, party := true, forces := false }

theorem secured_applies (hd : discrimination.Holds witness) (hn : ¬ necessary.Holds witness) : (secured .fullRight).applies witness := by
  refine ⟨hd, ?_⟩
  intro e he
  simp only [secured, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl
  · exact hn
  · exact fun h => Bool.noConfusion h
  · exact fun h => Reading.noConfusion h.1
  · exact fun h => Reading.noConfusion h.1

/-- The witness in words: a foreigner with permanent residence, for twenty years in BiH, wants to found with citizens a party for cleaner rivers that works by lawful means. Čl. 11 st. 1 forbids it because they are a foreigner. If the
difference is discrimination and the ban is not necessary in a democratic society in this case, the Constitution secures the freedom of čl. 22 of the Covenant to them. -/
theorem conflict (hd : discrimination.Holds witness) (hn : ¬ necessary.Holds witness) : GenuineConflict ban (secured .fullRight) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, secured_applies hd hn, true, rfl, fun hc => Bool.noConfusion hc⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The Constitution is the higher norm. That says which norm to apply and does not cure the ban. -/
theorem constitution_superior (r : Reading) : PrevailsBy .superior (secured r) ban :=
  ⟨Or.inl ⟨rfl, Nat.lt_succ_self 1⟩, fun h => h⟩

/-! ## Controls -/

/-- Against the Covenant alone the ban prevails, as the narrower and the later norm of one legal order and rank. -/
theorem covenant_alone_settled : Settled ban covenant := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Bool.noConfusion (h.2.2.1 ⟨false, false, false⟩ trivial).1
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Rank.noConfusion h.2.1
    · exact h

theorem not_genuine_covenant_alone (s : Founder) : ¬ GenuineConflictAt ban covenant s :=
  not_genuine_of_settled (Or.inl covenant_alone_settled)

/-- If the ban is necessary in a democratic society in the case, nothing collides, on any reading. -/
theorem no_collision_if_necessary (r : Reading) (s : Founder) (h : necessary.Holds s) : ¬ Collide ban (secured r) s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- If the difference between foreigners and citizens has a sufficient reason, nothing collides. -/
theorem no_collision_if_no_discrimination (r : Reading) (s : Founder) (h : ¬ discrimination.Holds s) : ¬ Collide ban (secured r) s :=
  fun hc => h hc.2.1.1

/-- If the Constitution gives foreigners no more than čl. 16 of the Convention leaves them, nothing collides. -/
theorem no_collision_if_convention_measure (s : Founder) : ¬ Collide ban (secured .conventionMeasure) s :=
  fun hc => hc.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_self _ _))) ⟨rfl, hc.1.1⟩

/-- If parties belong to the rights of citizens (Covenant čl. 25), nothing collides. -/
theorem no_collision_if_parties_for_citizens (s : Founder) : ¬ Collide ban (secured .partiesForCitizens) s :=
  fun hc => hc.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_self _ _)))) ⟨rfl, hc.1.1⟩

/-- The ban reaches neither citizens nor other associations (čl. 11 st. 2). -/
theorem ban_only_foreign_parties (s : Founder) (h : s.foreign = false ∨ s.party = false) : ¬ ban.applies s := by
  intro ha
  rcases h with h | h
  · exact Bool.noConfusion (h.symm.trans ha.1.1)
  · exact Bool.noConfusion (h.symm.trans ha.1.2)

end BihLaw.Findings.Bih3371
