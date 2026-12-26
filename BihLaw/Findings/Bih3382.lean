import BihLaw.Defeasible

/-!
# BIH-3382: a peaceful assembly in a protected nature park is banned unless it promotes nature protection (TK Zakon o javnom okupljanju čl. 14 tač. d, čl. 17 tač. c) vs everyone's freedom of peaceful assembly (European Convention čl. 11 and 14, Covenant čl. 21)

Formalized in MH-2378. Each theorem rests on one open term.

**The cantonal law** (Službene novine Tuzlanskog kantona 1/12, 11/15):
* čl. 14: 'Izuzetno od odredbe članka 13. ovog zakona, mirno okupljanje ne smije se održati: … d) u zaštićenim parkovima prirode, osim mirnih okupljanja koja imaju za cilj unapređenje i popularizaciju zaštite prirode i čovjekove
  okoline'. Čl. 13 lets an assembly be held on every suitable space (čl. 3). Unlike the laws of Kanton Sarajevo and Bosansko-podrinjski kanton, it names neither national parks nor historic dates.
* čl. 17: 'Zabranit će se održavanje mirnog okupljanja, ako: … c) ako je prijavljeno održavanje mirnog okupljanja na prostorima na kojima se, na temelju ovog zakona, ne smiju održati'; the police station or the Police Administration decides (čl. 18 st. 1).
  Čl. 38 st. 1 c and st. 2 fine the organiser who holds it there.
* čl. 12 st. 2: assemblies of parties and candidates in elections follow the state election law: written as an exception.
* čl. 5 st. 1 ('Samo ovim zakonom mogu se propisati ograničenja slobode javnog okupljanja koja su nužna u demokratskom društvu …') says who may lay down limits and gives the police no test for the single case.

**The Convention** (Bosnian translation of the Council of Europe), čl. 11 st. 1: 'Svako ima pravo na slobodu mirnog okupljanja'; st. 2: 'Ova prava neće biti ograničena izuzev na način propisan zakonom i koji je neohodan u demokratskom društvu
u interesu …' (listed aims, nature protection not among them); čl. 14: the rights are secured 'bez diskriminacije po bilo kojoj osnovi, kao što su … političko ili drugo mišljenje, … ili drugi status'; čl. 16 lets a state limit the political activity
of foreigners. It applies directly, stands above all other law (Ustav BiH čl. II st. 2) and binds every authority within the entities (st. 6), so the police have a duty under it.
**The Covenant**, čl. 21: only limits 'koja su potrebna u jednom demokratskom društvu'; čl. 2 st. 1: no distinction by 'političko ili drugo mišljenje' or 'svaku drugu okolnost'.
The English texts say the same ('Everyone', 'necessary in a democratic society', 'political or other opinion', 'other status').

**The open terms.** Whether the ban is necessary, and whether letting only some purposes in is discrimination, is for the courts. That the ban is fixed proves nothing by itself: a state may adopt general measures for pre-defined situations
(Lashmankin and Others v. Russia, 57818/09, § 434). For the hypothesis speak: a general ban on assemblies at certain places was found not necessary where nothing showed why single cases could not be examined (§§ 436 to 438, 442, on places near
courts); the Human Rights Committee wants limits to be 'content neutral' (General Comment 37, §§ 22, 48) and holds blanket restrictions presumptively disproportionate (§ 38). Against it: people do harm sensitive nature, and the law may
want few of them there. No judgment on assemblies in nature parks was found.

**The place.** The assembly could be held outside the park. The freedom is read as including the choice of the place (Lashmankin, § 405; General Comment 37, § 53, treats a limit on the place as one that must be justified). If it did not, nothing would
collide (`no_collision_if_place_not_protected`).

**The witness** is not the one of the candidate (better pay for the park's rangers), since that aim may itself count as promoting nature protection. Here the people ask for a bus line. A nature park may take in cultivated land, and what does not
endanger its essential features is allowed there (FBiH Zakon o zaštiti prirode čl. 138 st. 1, 2).
-/

namespace BihLaw.Findings.Bih3382

open BihLaw

inductive Place where
  | naturePark
  | nationalPark
  | elsewhere
  deriving Repr, DecidableEq

/-- What the assembly is for ('cilj'). -/
inductive Purpose where
  /-- the promotion of nature protection -/
  | natureProtection
  /-- the marking of an important historic date -/
  | historicDate
  | other
  deriving Repr, DecidableEq

/-- An assembly notified to the police. -/
structure Assembly where
  /-- 'mirno okupljanje' -/
  peaceful : Bool
  place : Place
  purpose : Purpose
  /-- held by a party or a candidate in elections, under the state election law -/
  electoral : Bool
  /-- a political activity of foreigners -/
  foreignPolitical : Bool
  deriving Repr

/-- What the police decide on the notice. -/
inductive Decision where
  | prohibit
  | letHappen
  deriving Repr, DecidableEq

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službene novine Tuzlanskog kantona 1/12, 11/15", article }

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

def covenantSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima",
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (text read: UN Mission in Kosovo, Bosnian translation)", article }

/-- `Holds`: banning this assembly at this place is necessary in a democratic society for an aim of čl. 11 st. 2. -/
def necessary : OpenTerm Assembly :=
  { term := "neohodan u demokratskom društvu", source := conventionSource "čl. 11 st. 2"
    decidedBy := "the court, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the article lists the aims and leaves the weighing of the ban against them to the court" }

/-- The same under the Covenant. -/
def necessaryCovenant : OpenTerm Assembly :=
  { term := "potrebna u jednom demokratskom društvu", source := covenantSource "čl. 21"
    decidedBy := "the court; internationally the Human Rights Committee"
    why := "the article lists the aims and leaves the weighing of the ban against them to whoever applies it" }

/-- `Holds`: to ban this assembly while one that differs only in its purpose is let is discrimination: the purpose is an opinion or another status, and the difference has no sufficient reason. -/
def discrimination : OpenTerm Assembly :=
  { term := "bez diskriminacije", source := conventionSource "čl. 14"
    decidedBy := "the court, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the text names grounds and does not say when a difference has a sufficient reason" }

/-- čl. 14 tač. d, čl. 17 tač. c (quoted above). Conditions: a peaceful assembly notified for a protected nature park; its aim is not the promotion of nature protection.
Exception: assemblies in elections (čl. 12 st. 2). Compliant: the police ban it. -/
def ban : Norm Assembly Decision :=
  { source := cantonSource "čl. 14 tač. d, čl. 17 tač. c"
    scope := fun s => s.peaceful = true ∧ s.place = .naturePark ∧ s.purpose ≠ .natureProtection
    exceptions := [{ source := cantonSource "čl. 12 st. 2", holds := fun s => s.electoral = true }]
    deontic := .duty fun _ c => c = .prohibit }

/-- Convention čl. 11 with Ustav BiH čl. II st. 6 (above). Condition: a peaceful assembly. Exceptions: a limit necessary in a democratic society (st. 2); political activity of foreigners (čl. 16). Compliant: the police let it happen.
Priority over all other law: Ustav BiH čl. II st. 2, 'Ovi akti imaju prioritet nad svim ostalim zakonima.' -/
def freedom : Norm Assembly Decision :=
  { source := conventionSource "čl. 11"
    scope := fun s => s.peaceful = true
    exceptions := [
      { source := conventionSource "čl. 11 st. 2", holds := fun s => necessary.Holds s },
      { source := conventionSource "čl. 16", holds := fun s => s.foreignPolitical = true }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun _ c => c = .letHappen }

/-- Covenant čl. 21 (quoted above). It has no article on the political activity of foreigners. No priority clause is claimed for it: Ustav BiH čl. II st. 2 names the Convention only. -/
def covenantFreedom : Norm Assembly Decision :=
  { source := covenantSource "čl. 21"
    scope := fun s => s.peaceful = true
    exceptions := [{ source := covenantSource "čl. 21", holds := fun s => necessaryCovenant.Holds s }]
    deontic := .duty fun _ c => c = .letHappen }

/-- Convention čl. 14 with čl. 11 (quoted above). Conditions: a peaceful assembly; the cantonal law would not ban one that differs from it only by promoting nature protection; that difference is discrimination. Exception: čl. 16.
Compliant: the police let this one happen as well. -/
def equalFreedom : Norm Assembly Decision :=
  { source := conventionSource "čl. 14, čl. 11"
    scope := fun s => s.peaceful = true ∧ ¬ ban.applies { s with purpose := .natureProtection } ∧ discrimination.Holds s
    exceptions := [{ source := conventionSource "čl. 16", holds := fun s => s.foreignPolitical = true }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun _ c => c = .letHappen }

/-- Twenty residents of a village inside a protected nature park, asking for a bus line. -/
def witness : Assembly := { peaceful := true, place := .naturePark, purpose := .other, electoral := false, foreignPolitical := false }

theorem ban_applies : ban.applies witness := by
  refine ⟨⟨rfl, rfl, fun h => Purpose.noConfusion h⟩, ?_⟩
  intro e he
  simp only [ban, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun h => Bool.noConfusion h

/-- Only the purpose counts: the same people at the same place, for nature protection, are never banned under this rule. -/
theorem nature_protection_may (s : Assembly) : ¬ ban.applies { s with purpose := .natureProtection } :=
  fun ha => ha.1.2.2 rfl

theorem freedom_applies (h : ¬ necessary.Holds witness) : freedom.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [freedom, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact h
  · exact fun hf => Bool.noConfusion hf

theorem covenant_applies (h : ¬ necessaryCovenant.Holds witness) : covenantFreedom.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [covenantFreedom, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact h

theorem equal_applies (h : discrimination.Holds witness) : equalFreedom.applies witness := by
  refine ⟨⟨rfl, nature_protection_may witness, h⟩, ?_⟩
  intro e he
  simp only [equalFreedom, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun hf => Bool.noConfusion hf

/-- No decision both bans the assembly and lets it happen. -/
theorem no_decision (c : Decision) : ¬ (c = .prohibit ∧ c = .letHappen) :=
  fun ⟨h, h'⟩ => Decision.noConfusion (h.symm.trans h')

/-- The witness in words: twenty residents of a village inside a protected nature park notify, in time and in order, an assembly of one hour by day on the village car park, to ask for a bus line. They disturb nobody and harm nothing.
čl. 14 d and the article on bans oblige the police to ban it, because it does not promote nature protection. If that ban is not necessary in a democratic society in this case, čl. 11 of the Convention obliges them to let it happen.
The norms stand in different legal orders and neither yields. -/
theorem conflict (h : ¬ necessary.Holds witness) : GenuineConflict ban freedom :=
  ⟨witness, ⟨ban_applies, freedom_applies h, no_decision⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The same against the Covenant. -/
theorem conflict_covenant (h : ¬ necessaryCovenant.Holds witness) : GenuineConflict ban covenantFreedom :=
  ⟨witness, ⟨ban_applies, covenant_applies h, no_decision⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The same against čl. 14 of the Convention, if the difference by purpose is discrimination. -/
theorem conflict_discrimination (h : discrimination.Holds witness) : GenuineConflict ban equalFreedom :=
  ⟨witness, ⟨ban_applies, equal_applies h, no_decision⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The Convention is the norm to apply (Ustav BiH čl. II st. 2); that does not cure the ban. -/
theorem freedom_superior : PrevailsBy .superior freedom ban ∧ PrevailsBy .superior equalFreedom ban :=
  ⟨⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩, ⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩⟩

/-! ## Controls -/

/-- If the ban is necessary in a democratic society in the case, nothing collides there. -/
theorem no_collision_if_necessary (s : Assembly) (h : necessary.Holds s) : ¬ Collide ban freedom s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

theorem no_collision_covenant_if_necessary (s : Assembly) (h : necessaryCovenant.Holds s) : ¬ Collide ban covenantFreedom s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- If the difference by purpose is no discrimination, čl. 14 adds nothing. -/
theorem no_collision_if_no_discrimination (s : Assembly) (h : ¬ discrimination.Holds s) : ¬ Collide ban equalFreedom s :=
  fun hc => h hc.2.1.1.2.2

/-- Nothing collides under the Convention where the assembly is a political activity of foreigners (čl. 16). -/
theorem no_collision_if_foreign_political (s : Assembly) (h : s.foreignPolitical = true) : ¬ Collide ban freedom s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self _ _), h⟩

/-- Here not even an assembly that marks an important historic date is let, unlike under the laws of Kanton Sarajevo and Bosansko-podrinjski kanton. -/
theorem historic_date_banned : ban.applies { witness with purpose := .historicDate } :=
  ⟨⟨rfl, rfl, fun h => Purpose.noConfusion h⟩, fun e he => by
    simp only [ban, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact fun h => Bool.noConfusion h⟩

/-- The rule bans nothing outside the parks. -/
theorem elsewhere_may (s : Assembly) (h : s.place = .elsewhere) : ¬ ban.applies s := by
  intro ha
  have hp := ha.1.2.1
  rw [h] at hp
  simp at hp

/-- The reading not taken: the freedom gives no say in the place, so a ban that leaves every other place open does not touch it. -/
def placeNotProtected : Norm Assembly Decision := { freedom with deontic := .duty fun _ _ => True }

theorem no_collision_if_place_not_protected (s : Assembly) : ¬ Collide ban placeNotProtected s :=
  fun hc => hc.2.2 .prohibit ⟨rfl, trivial⟩

end BihLaw.Findings.Bih3382
