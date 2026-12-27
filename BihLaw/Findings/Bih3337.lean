import BihLaw.Defeasible

/-!
# BIH-3337: religious communities may not organise political gatherings (HNK Zakon o javnom okupljanju čl. 2 st. 2, čl. 17 st. 5) vs everyone's freedom of peaceful assembly (European Convention čl. 11, Ustav BiH čl. II)

Formalized in MH-2367. The result rests on one open term.

**The cantonal law** (Službene novine Hercegovačko-neretvanskog kantona 4/00, 13/08):
* čl. 2 st. 2: 'Vjerske zajednice ne mogu organizovati političke skupove.' Čl. 17 st. 5 fines the community 2000 KM and its responsible person 500 KM.
* 'Politički skup' is not defined. Čl. 2 st. 1 counts among public gatherings those 'organizovana u svrhu javnog izražavanja misli ili ostvarivanja političkih interesa građana'; the witness is one on every reading of the words.
* No article makes an exception, asks for a danger or lets the police look at the case. Any other organiser may hold the same gathering (`others_may`).

**The Convention** (Bosnian translation of the Council of Europe), čl. 11 st. 1: 'Svako ima pravo na slobodu mirnog okupljanja i udruživanja s drugima'. St. 2: 'Ova prava neće biti ograničena izuzev na način propisan zakonom i koji
je neohodan u demokratskom društvu u interesu …' (listed aims). Čl. 14: the rights are secured 'bez diskriminacije po bilo kojoj osnovi, kao što su … vjeroispovijest'. Čl. 16 lets a state limit the political activity of foreigners: an exception.

**The Constitution of BiH**, čl. II st. 2: the rights of the Convention 'se direktno primjenjuju u Bosni i Hercegovini. Ovi akti imaju prioritet nad svim ostalim zakonima.' St. 3 i) lists the freedom of peaceful assembly, which 'sva lica' enjoy,
st. 4 forbids discrimination, st. 6 binds every authority within the entities. This is no treaty that binds only the state (`docs/method/conflicts.md`): it speaks to courts and authorities directly.

**The open term.** Whether this ban is 'neohodan u demokratskom društvu' for one of the listed aims is for the courts. The theorem supposes that for the witness it is not. If it is, nothing collides (`no_collision_if_necessary`).
For the ban speaks that a state may want religious communities out of politics; against it that it is general, without exception and without regard to any danger, and picks its addressees by religion. No judgment on this was read.

**'Svako'** is read as including a religious community, as the text makes no exception and čl. 11 speaks of acting 'with others'. If only natural persons had the freedom, the community's own claim would fall away
(`no_collision_if_only_natural_persons`).
-/

namespace BihLaw.Findings.Bih3337

open BihLaw

inductive Organiser where
  | religiousCommunity
  | otherLegalPerson
  | naturalPerson
  deriving Repr, DecidableEq

/-- A gathering someone wants to organise in the canton. -/
structure Gathering where
  organiser : Organiser
  /-- the organiser is foreign -/
  foreign : Bool
  /-- 'politički skup' -/
  political : Bool
  /-- 'mirno okupljanje' -/
  peaceful : Bool
  deriving Repr

/-- Whether the organiser organises it. -/
abbrev Organises := Bool

def hnkSource : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/00, 13/08", article := "čl. 2 st. 2, čl. 17 st. 5" }

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

def constitutionSource : Source :=
  { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine",
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09", article := "čl. II st. 2, 3 tač. i, st. 4" }

/-- `Holds`: forbidding this organiser this gathering is necessary in a democratic society for an aim of čl. 11 st. 2. -/
def necessary : OpenTerm Gathering :=
  { term := "neohodan u demokratskom društvu", source := conventionSource "čl. 11 st. 2"
    decidedBy := "the court, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the article lists the aims and leaves the weighing of the ban against them to the court" }

/-- Čl. 2 st. 2 (quoted above). Conditions: the organiser is a religious community, the gathering political. Compliant: it does not organise it. -/
def ban : Norm Gathering Organises :=
  { source := hnkSource
    scope := fun s => s.organiser = .religiousCommunity ∧ s.political = true
    deontic := .duty fun _ c => c = false }

/-- Convention čl. 11 st. 1 (quoted above). Condition: a peaceful gathering. Exceptions: a limit necessary in a democratic society (st. 2); political activity of foreigners (čl. 16). Allowed: to organise it.
Priority over all other law: Constitution čl. II st. 2. -/
def freedom : Norm Gathering Organises :=
  { source := conventionSource "čl. 11"
    scope := fun s => s.peaceful = true
    exceptions := [
      { source := conventionSource "čl. 11 st. 2", holds := fun s => necessary.Holds s },
      { source := conventionSource "čl. 16", holds := fun s => s.foreign = true ∧ s.political = true }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .permission fun _ c => c = true }

/-- The same freedom as the Constitution secures it (čl. II st. 3 i), with the limits of the Convention, to which st. 3 refers ('prava i slobode iz stava 2. ovog člana'). -/
def constitutionalFreedom : Norm Gathering Organises :=
  { freedom with source := constitutionSource, outranks := fun _ => False }

/-- A religious community from the canton calls a peaceful gathering against a bill. -/
def witness : Gathering := { organiser := .religiousCommunity, foreign := false, political := true, peaceful := true }

theorem freedom_applies (h : ¬ necessary.Holds witness) : freedom.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [freedom, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact h
  · exact fun hf => Bool.noConfusion hf.1

/-- The witness in words: a religious community with its seat in Mostar calls its members to a peaceful gathering against a bill. Čl. 2 st. 2 forbids it and čl. 17 st. 5 fines it, whatever the danger. If the ban is not necessary in a
democratic society in this case, čl. 11 of the Convention lets the community hold it. Cantonal law does not prevail over the Convention, and neither text yields. -/
theorem conflict (h : ¬ necessary.Holds witness) : GenuineConflict ban freedom :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, freedom_applies h, true, rfl, fun hc => Bool.noConfusion hc⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The same against the Constitution itself. -/
theorem conflict_constitution (h : ¬ necessary.Holds witness) : GenuineConflict ban constitutionalFreedom :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, freedom_applies h, true, rfl, fun hc => Bool.noConfusion hc⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The freedom is the norm to apply (Constitution čl. II st. 2, čl. III st. 3 b); that does not cure the ban. -/
theorem freedom_superior : PrevailsBy .superior freedom ban ∧ PrevailsBy .superior constitutionalFreedom ban :=
  ⟨⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩, ⟨Or.inr (Or.inl ⟨rfl, rfl, Or.inr (Or.inr ⟨_, rfl⟩)⟩), fun h => h⟩⟩

/-! ## Controls -/

/-- If the ban is necessary in a democratic society in the case, nothing collides there. -/
theorem no_collision_if_necessary (s : Gathering) (h : necessary.Holds s) : ¬ Collide ban freedom s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- The reading not taken: a clear line drawn by a law is enough by itself, whether or not it is necessary in the case (added in the cross-check, MH-2483). -/
def freedomIfLineSuffices : Norm Gathering Organises :=
  { freedom with exceptions := [{ source := conventionSource "čl. 11 st. 2", holds := ban.scope }] }

/-- On that reading nothing collides. -/
theorem no_collision_if_line_suffices (s : Gathering) : ¬ Collide ban freedomIfLineSuffices s :=
  fun hc => not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, hc.1.1⟩ hc

/-- Nor does anything collide where the community is foreign (Convention čl. 16). -/
theorem no_collision_if_foreign (s : Gathering) (h : s.foreign = true) : ¬ Collide ban freedom s :=
  fun hc =>
    have hd : freedom.Defeated s := ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self _ _), h, hc.1.1.2⟩
    not_collide_of_defeated_right hd hc

/-- The ban reaches no other organiser of the same gathering: only the organiser's religious character counts. -/
theorem others_may (s : Gathering) (h : s.organiser ≠ .religiousCommunity) : ¬ ban.applies s :=
  fun ha => h ha.1.1

/-- The reading not taken: only natural persons have the freedom. -/
def onlyNaturalPersons : Norm Gathering Organises :=
  { freedom with scope := fun s => s.peaceful = true ∧ s.organiser = .naturalPerson }

theorem no_collision_if_only_natural_persons (s : Gathering) : ¬ Collide ban onlyNaturalPersons s :=
  fun hc => Organiser.noConfusion (hc.1.1.1.symm.trans hc.2.1.1.2)

end BihLaw.Findings.Bih3337
