import BihLaw.Findings.Bih3797

/-!
# BIH-3798: a peaceful assembly in a national or nature park is banned unless it promotes nature protection or marks a historic date (RS Zakon o javnom okupljanju čl. 12 tač. v, čl. 13 st. 1 tač. v) vs everyone's freedom of peaceful assembly (European Convention čl. 11 and 14, Covenant čl. 21)

Formalized in MH-2658. Each theorem rests on one open term. The law is quoted in `BihLaw/Findings/Bih3797.lean`, whose types and `ban` are used here: `Held` is whether the police let the assembly be held. The twins are BIH-3381 (Kanton Sarajevo, almost the
same words) and BIH-3382.

**The Convention** (Bosnian translation of the Council of Europe), čl. 11 st. 1: 'Svako ima pravo na slobodu mirnog okupljanja'; st. 2: 'Ova prava neće biti ograničena izuzev na način propisan zakonom i koji je neohodan u demokratskom društvu u interesu …'
(listed aims, nature protection not among them); čl. 14: the rights are secured 'bez diskriminacije po bilo kojoj osnovi'; čl. 16 lets a state limit the political activity of foreigners. It applies directly and stands above all other law (Ustav BiH čl. II
st. 2) and binds every authority within the entities (st. 6), so the police have a duty under it.
**The Covenant**, čl. 21: only limits 'koja su potrebna u jednom demokratskom društvu'; čl. 2 st. 1: 'bez obzira naročito na … političko ili drugo mišljenje'.

**The open terms.** Whether the ban is necessary in the case, and whether letting only some purposes in is discrimination, is for the courts. That the ban is fixed proves nothing by itself: a legislator may draw a clear line. Nature protection would have to
be drawn from another aim of st. 2 (public order, health, the rights of others); that is part of the open term. Čl. 5 of the law names the aims of its limits and gives the police no test.

**The place.** The assembly could be held outside the park. The freedom is read as including the choice of the place; if it did not, nothing would collide (`no_collision_if_place_not_protected`).
-/

namespace BihLaw.Findings.Bih3798

open Bih3797

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

def covenantSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima",
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (text read: UN Mission in Kosovo, Bosnian translation)", article }

/-- `Holds`: banning this assembly at this place is necessary in a democratic society for an aim of čl. 11 st. 2. -/
def necessary : OpenTerm Assembly :=
  { term := "neohodan u demokratskom društvu", source := conventionSource "čl. 11 st. 2"
    decidedBy := "the police and the courts, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the article lists the aims and leaves the weighing of the ban against them to the court" }

/-- The same under the Covenant. -/
def necessaryCovenant : OpenTerm Assembly :=
  { term := "potrebna u jednom demokratskom društvu", source := covenantSource "čl. 21"
    decidedBy := "the police and the courts of BiH; the Human Rights Committee gives its views"
    why := "the article lists the aims and leaves the weighing of the ban against them to whoever applies it" }

/-- `Holds`: to ban this assembly while one that differs only in its purpose is let is discrimination: the purpose is an opinion or another status, and the difference has no sufficient reason. -/
def discrimination : OpenTerm Assembly :=
  { term := "bez diskriminacije", source := conventionSource "čl. 14"
    decidedBy := "the court, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the text names grounds and does not say when a difference has a sufficient reason" }

/-- Convention čl. 11 (above). Condition: a peaceful assembly. Exceptions: a limit necessary in a democratic society (st. 2); political activity of foreigners (čl. 16). Compliant: the police let it be held.
Priority over all other law: Ustav BiH čl. II st. 2, 'Ovi akti imaju prioritet nad svim ostalim zakonima.' -/
def freedom : Norm Assembly Held :=
  { source := conventionSource "čl. 11"
    scope := fun s => s.peaceful = true
    exceptions := [
      { source := conventionSource "čl. 11 st. 2", holds := fun s => necessary.Holds s },
      { source := conventionSource "čl. 16", holds := fun s => s.foreignPolitical = true }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun _ c => c = true }

/-- Covenant čl. 21 (above). No priority clause is claimed for it: Ustav BiH čl. II st. 2 names the Convention only. -/
def covenantFreedom : Norm Assembly Held :=
  { source := covenantSource "čl. 21"
    scope := fun s => s.peaceful = true
    exceptions := [{ source := covenantSource "čl. 21", holds := fun s => necessaryCovenant.Holds s }]
    deontic := .duty fun _ c => c = true }

/-- Convention čl. 14 with čl. 11 (above). Conditions: a peaceful assembly; the law would not ban one that differs from it only by promoting nature protection; that difference is discrimination. Exception: čl. 16. Compliant: the police let this one be held
as well. -/
def equalFreedom : Norm Assembly Held :=
  { source := conventionSource "čl. 14, čl. 11"
    scope := fun s => s.peaceful = true ∧ ¬ ban.applies { s with purpose := .natureProtection } ∧ discrimination.Holds s
    exceptions := [{ source := conventionSource "čl. 16", holds := fun s => s.foreignPolitical = true }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun _ c => c = true }

theorem freedom_applies (h : ¬ necessary.Holds witness) : freedom.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [freedom, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact h
  · exact fun hf => Bool.noConfusion hf

theorem covenant_applies (h : ¬ necessaryCovenant.Holds witness) : covenantFreedom.applies witness :=
  ⟨rfl, fun e he => by rw [List.mem_singleton.1 he]; exact h⟩

theorem equal_applies (h : discrimination.Holds witness) : equalFreedom.applies witness :=
  ⟨⟨rfl, other_purposes_may witness _ (fun h => Purpose.noConfusion h), h⟩,
    fun e he => by rw [List.mem_singleton.1 he]; exact fun hf => Bool.noConfusion hf⟩

theorem no_decision (c : Held) : ¬ (c = false ∧ c = true) :=
  fun ⟨h, h'⟩ => Bool.noConfusion (h.symm.trans h')

/-- The witness in words (that of BIH-3797): twenty residents of a village inside a national park report, in time and in due form, an assembly of one hour by day on the village car park, to ask for a bus line. They disturb nobody and harm nothing. The law
obliges the police to ban it, because it neither promotes nature protection nor marks a historic date. If that ban is not necessary in a democratic society in this case, čl. 11 of the Convention obliges them to let it be held. The norms stand in different
legal orders and neither yields. -/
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
theorem freedom_superior : PrevailsBy .superior freedom ban :=
  ⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩

/-! ## Controls -/

/-- If the ban is necessary in the case, nothing collides there. -/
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

/-- The reading not taken: a fixed line drawn by a clear law is within čl. 11 st. 2 by itself. -/
def freedomIfLineSuffices : Norm Assembly Held :=
  { freedom with exceptions := [{ source := conventionSource "čl. 11 st. 2", holds := fun _ => True }] }

theorem no_collision_if_line_suffices (s : Assembly) : ¬ Collide ban freedomIfLineSuffices s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, trivial⟩

/-- The reading not taken: the freedom gives no say in the place, so a ban that leaves every other place open does not touch it. -/
def placeNotProtected : Norm Assembly Held := { freedom with deontic := .duty fun _ _ => True }

theorem no_collision_if_place_not_protected (s : Assembly) : ¬ Collide ban placeNotProtected s :=
  fun hc => hc.2.2 false ⟨rfl, trivial⟩

end BihLaw.Findings.Bih3798
