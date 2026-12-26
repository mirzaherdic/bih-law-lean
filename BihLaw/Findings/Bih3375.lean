import BihLaw.Defeasible

/-!
# BIH-3375: a foreigner without temporary or permanent residence cannot be a member of an association (FBiH Zakon o udruženjima i fondacijama čl. 16 st. 1) vs everyone's freedom of association (European Convention čl. 11, Covenant čl. 22)

Formalized in MH-2376. The result rests on one open term for each treaty.

**The federal law** (Službene novine Federacije BiH 45/02), čl. 16 st. 1: 'Član udruženja može biti državljanin Bosne i Hercegovine, strano lice koje ima stalni ili privremeni boravak u Bosni i Hercegovini, ili pravno lice koje dobrovoljno pristupi
udruženju na način propisan statutom.'
* **Residence**: the state law on foreigners (čl. 47 st. 1) knows four kinds, 'vizni', 'bezvizni', 'privremeni' and 'stalni boravak'. Čl. 16 names the last two, so someone in BiH on a visa or without one is left out.
* **The list is read as closed**, although it says 'može biti': otherwise the words on residence would have no use. The statute settles the way of joining, not who may join. If the list were open, nothing would collide (`no_collision_if_list_open`).
* **Honorary members** (st. 3: 'Statutom udruženja može se predvidjeti postojanje počasnih članova') are a separate kind the statute may create; the article gives them no rights. The ban leaves that way open, but it is not membership
  and depends on the statute. Only if the freedom were satisfied by it would nothing collide (`no_collision_if_honorary_enough`).
* No fine is laid down for admitting such a member (čl. 51). The membership is still not one the law allows.

**The Convention** (Bosnian translation of the Council of Europe), čl. 11 st. 1: 'Svako ima pravo na slobodu mirnog okupljanja i udruživanja s drugima'; st. 2: 'Ova prava neće biti ograničena izuzev na način propisan zakonom i koji je neohodan u
demokratskom društvu u interesu …' (listed aims); čl. 1: 'svim licima pod svojom jurisdikcijom'; čl. 16: limits on the political activity of foreigners. It applies directly and stands above all other law (Ustav BiH čl. II st. 2).
**The Covenant**, čl. 22 st. 1: 'Svako lice ima pravo da se slobodno udruži sa drugim licima'; st. 2: only limits 'koja su potrebna u demokratskom društvu'; čl. 2 st. 1: persons on the territory and under the jurisdiction of the state.
The person who stays abroad is therefore left out (`no_collision_if_abroad`). The English texts say the same.
The Human Rights Committee says so of foreigners: 'Aliens receive the benefit of the right of peaceful assembly and of freedom of association' (General Comment 15, § 7).

**The open term.** Whether the ban is necessary in a democratic society is for the courts. That it is fixed proves nothing by itself, since a legislator may draw a clear line. The theorem supposes that it is not necessary for the witness.
No judgment on residence as a condition of membership was found.
-/

namespace BihLaw.Findings.Bih3375

open BihLaw

/-- Kinds of stay (state Zakon o strancima čl. 47 st. 1), and no stay at all. -/
inductive Stay where
  | none | visa | visaFree | temporary | permanent
  deriving Repr, DecidableEq

/-- A natural person whom an association of the Federation would accept as a member. -/
structure Applicant where
  /-- 'državljanin Bosne i Hercegovine' -/
  citizen : Bool
  stay : Stay
  /-- present in Bosnia and Herzegovina, under its jurisdiction -/
  inBiH : Bool
  /-- membership would be a political activity -/
  political : Bool
  deriving Repr

inductive Conduct where
  | staysOut
  | joinsAsMember
  /-- čl. 16 st. 3, where the statute provides for it -/
  | joinsAsHonorary
  deriving Repr, DecidableEq

def zufSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o udruženjima i fondacijama",
    gazette := "Službene novine Federacije BiH 45/02", article := "čl. 16 st. 1" }

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

def covenantSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima",
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (text read: UN Mission in Kosovo, Bosnian translation)", article }

/-- `Holds`: keeping this person out of the association is necessary in a democratic society for an aim of čl. 11 st. 2. -/
def necessary : OpenTerm Applicant :=
  { term := "neohodan u demokratskom društvu", source := conventionSource "čl. 11 st. 2"
    decidedBy := "the court, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the article lists the aims and leaves the weighing of the ban against them to the court" }

/-- The same under the Covenant. -/
def necessaryCovenant : OpenTerm Applicant :=
  { term := "potrebna u demokratskom društvu", source := covenantSource "čl. 22 st. 2"
    decidedBy := "the court; internationally the Human Rights Committee"
    why := "the article lists the aims and leaves the weighing of the ban against them to whoever applies it" }

/-- Čl. 16 st. 1 (quoted above). Conditions: a natural person, not a citizen, without temporary or permanent residence. Compliant: the person does not become a member; honorary membership (st. 3) is not touched. -/
def ban : Norm Applicant Conduct :=
  { source := zufSource
    scope := fun s => s.citizen = false ∧ s.stay ≠ .temporary ∧ s.stay ≠ .permanent
    deontic := .duty fun _ c => c ≠ .joinsAsMember }

/-- Convention čl. 11 st. 1 with čl. 1 (quoted above). Condition: a person under the jurisdiction of BiH. Exceptions: a limit necessary in a democratic society (st. 2); political activity of a foreigner (čl. 16).
Allowed: to join an association that accepts the person. Priority over all other law: Ustav BiH čl. II st. 2, 'Ovi akti imaju prioritet nad svim ostalim zakonima.' -/
def freedom : Norm Applicant Conduct :=
  { source := conventionSource "čl. 11"
    scope := fun s => s.inBiH = true
    exceptions := [
      { source := conventionSource "čl. 11 st. 2", holds := fun s => necessary.Holds s },
      { source := conventionSource "čl. 16", holds := fun s => s.political = true ∧ s.citizen = false }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .permission fun _ c => c = .joinsAsMember ∨ c = .joinsAsHonorary }

/-- Covenant čl. 22 with čl. 2 st. 1 (quoted above). It has no article on the political activity of foreigners.
Priority over the Federation's legislation: Ustav Federacije BiH čl. VII.3, 'U slučaju nesaglasnosti međunarodnog ugovora, odnosno sporazuma i zakonodavstva, preovladava međunarodni ugovor, odnosno sporazum.' -/
def covenantFreedom : Norm Applicant Conduct :=
  { source := covenantSource "čl. 22"
    scope := fun s => s.inBiH = true
    exceptions := [{ source := covenantSource "čl. 22 st. 2", holds := fun s => necessaryCovenant.Holds s }]
    outranks := fun src => src.jurisdiction = .fbih ∧ src.rank ≠ .constitution
    deontic := .permission fun _ c => c = .joinsAsMember ∨ c = .joinsAsHonorary }

/-- A foreigner in BiH for a month without a visa wants to join a mountaineering association. -/
def witness : Applicant := { citizen := false, stay := .visaFree, inBiH := true, political := false }

theorem ban_applies : ban.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Stay.noConfusion h, fun h => Stay.noConfusion h⟩

theorem freedom_applies (h : ¬ necessary.Holds witness) : freedom.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [freedom, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact h
  · exact fun hf => Bool.noConfusion hf.1

theorem covenant_applies (h : ¬ necessaryCovenant.Holds witness) : covenantFreedom.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [covenantFreedom, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact h

/-- The witness in words: a foreigner who is lawfully in BiH for a month without a visa wants to become a member of a mountaineering association in the Federation that would accept them. They have neither temporary nor permanent residence, so čl. 16
st. 1 shuts them out. If that is not necessary in a democratic society in their case, čl. 11 of the Convention lets them join. The two norms stand in different legal orders and neither yields. -/
theorem conflict (h : ¬ necessary.Holds witness) : GenuineConflict ban freedom :=
  ⟨witness, ⟨ban_applies, freedom_applies h, .joinsAsMember, Or.inl rfl, fun hc => hc rfl⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The same against the Covenant. -/
theorem conflict_covenant (h : ¬ necessaryCovenant.Holds witness) : GenuineConflict ban covenantFreedom :=
  ⟨witness, ⟨ban_applies, covenant_applies h, .joinsAsMember, Or.inl rfl, fun hc => hc rfl⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The Convention (Ustav BiH čl. II st. 2) and the Covenant (Ustav Federacije BiH čl. VII.3) are the norms to apply; that does not cure the ban. -/
theorem freedom_superior : PrevailsBy .superior freedom ban ∧ PrevailsBy .superior covenantFreedom ban :=
  ⟨⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩, ⟨Or.inr (Or.inr ⟨rfl, fun h => Rank.noConfusion h⟩), fun h => h⟩⟩

/-! ## Controls -/

/-- If the ban is necessary in a democratic society in the case, nothing collides there. -/
theorem no_collision_if_necessary (s : Applicant) (h : necessary.Holds s) : ¬ Collide ban freedom s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

theorem no_collision_covenant_if_necessary (s : Applicant) (h : necessaryCovenant.Holds s) :
    ¬ Collide ban covenantFreedom s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- Nor under the Convention where membership is a political activity (čl. 16). -/
theorem no_collision_if_political (s : Applicant) (h : s.political = true) : ¬ Collide ban freedom s :=
  fun hc =>
    have hd : freedom.Defeated s := ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self _ _), h, hc.1.1.1⟩
    not_collide_of_defeated_right hd hc

/-- A foreigner who stays abroad is outside both treaties as read here. -/
theorem no_collision_if_abroad (s : Applicant) (h : s.inBiH = false) :
    ¬ Collide ban freedom s ∧ ¬ Collide ban covenantFreedom s :=
  ⟨fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1), fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1)⟩

/-- Foreigners with temporary or permanent residence may join. -/
theorem residents_may (s : Applicant) (h : s.stay = .temporary ∨ s.stay = .permanent) : ¬ ban.applies s :=
  fun ha => h.elim ha.1.2.1 ha.1.2.2

/-- The reading not taken: čl. 16 st. 1 names members by way of example and forbids no one. -/
def listOpen : Norm Applicant Conduct := { ban with deontic := .duty fun _ _ => True }

theorem no_collision_if_list_open (s : Applicant) : ¬ Collide listOpen freedom s :=
  fun ⟨_, _, _, _, hn⟩ => hn trivial

/-- The reading not taken: honorary membership is all the freedom asks for. -/
def honoraryEnough : Norm Applicant Conduct := { freedom with deontic := .permission fun _ c => c = .joinsAsHonorary }

theorem no_collision_if_honorary_enough (s : Applicant) : ¬ Collide ban honoraryEnough s :=
  fun ⟨_, _, _, hp, hn⟩ => hn fun hc => Conduct.noConfusion (hp.symm.trans hc)

end BihLaw.Findings.Bih3375
