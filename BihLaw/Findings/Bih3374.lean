import BihLaw.Defeasible

/-!
# BIH-3374: foreigners living in the Federation for less than a year cannot found an association (FBiH Zakon o udruženjima i fondacijama čl. 11 st. 1) vs everyone's freedom of association (European Convention čl. 11, Covenant čl. 22)

Formalized in MH-2376. The result rests on one open term for each treaty.

**The federal law** (Službene novine Federacije BiH 45/02), čl. 11 st. 1: 'Udruženje mogu osnovati najmanje tri fizička odnosno pravna lica koja su državljani Bosne i Hercegovine, ili stranci koji su stalno nastanjeni ili borave duže od
jedne godine na teritoriji Federacije sami ili zajedno s građanima Federacije.' No article makes an exception or lets the registering body look at the case.
* **The list is read as closed.** Otherwise its words on citizenship and on the year would have no use. The law speaks differently where it means anyone: a foundation may be founded by 'jedno ili više domaćih odnosno stranih fizičkih ili pravnih lica'
  (čl. 20 st. 1). Against it: čl. 31 does not name unqualified founders among the defects and grounds on which registration is refused. If the list were only an example, nothing would collide (`no_collision_if_list_open`).
* **A mixed group.** Whether three qualified founders may take in a fourth who is not qualified is open; the milder reading is encoded (three qualified founders are enough), and the witness has none.
* The state law on foreigners sends back to these rules (čl. 11 st. 2: 'Stranci mogu osnivati udruženja prema propisima kojima se uređuje osnivanje …') and adds nothing.

**The Convention** (Bosnian translation of the Council of Europe), čl. 11 st. 1: 'Svako ima pravo na slobodu mirnog okupljanja i udruživanja s drugima'; st. 2: 'Ova prava neće biti ograničena izuzev na način propisan zakonom i koji je neohodan u
demokratskom društvu u interesu …' (listed aims); čl. 1: the rights belong to 'svim licima pod svojom jurisdikcijom'; čl. 16 lets a state limit the political activity of foreigners. It applies directly and stands above all other law
(Ustav BiH čl. II st. 2), so it is no treaty that binds only the state.
**The Covenant**, čl. 22 st. 1: 'Svako lice ima pravo da se slobodno udruži sa drugim licima'; st. 2: only limits 'koja su potrebna u demokratskom društvu'; čl. 2 st. 1: all persons on the territory and under the jurisdiction of the state.
The English texts of both articles say the same ('Everyone', 'necessary in a democratic society').
The Human Rights Committee says so of foreigners: 'Aliens receive the benefit of the right of peaceful assembly and of freedom of association' (General Comment 15, § 7).

**Freedom and legal person.** The texts do not say that the freedom includes founding a legal person. The European Court of Human Rights does: Sidiropoulos and Others v. Greece (26695/95), § 40; Gorzelik and Others v. Poland (44158/98,
Grand Chamber), § 88. If it covered only informal groups, nothing would collide (`no_collision_if_informal_only`).

**The open term.** Whether the ban is necessary in a democratic society is for the courts. That the ban is fixed proves nothing by itself, since a legislator may draw a clear line. The theorem supposes that it is not necessary for the witness.
No judgment on a period of residence for founders was found.
-/

namespace BihLaw.Findings.Bih3374

open BihLaw

/-- One natural person among the founders. -/
structure Founder where
  /-- 'državljanin Bosne i Hercegovine' -/
  citizen : Bool
  /-- 'stalno nastanjen' in the Federation -/
  settled : Bool
  /-- full months of residence 'na teritoriji Federacije' -/
  months : Nat
  deriving Repr, DecidableEq

/-- Whom čl. 11 st. 1 names. 'Duže od jedne godine' is read as more than twelve months. -/
def Founder.qualified (f : Founder) : Bool := f.citizen || f.settled || decide (12 < f.months)

/-- A group that wants to found an association in the Federation. -/
structure Group where
  founders : List Founder
  /-- they are in Bosnia and Herzegovina, under its jurisdiction -/
  inBiH : Bool
  /-- the association would be a political activity -/
  political : Bool
  deriving Repr

inductive Conduct where
  | nothing
  /-- they meet and act together without founding anything -/
  | informal
  /-- they found an association, a legal person once registered -/
  | found
  deriving Repr, DecidableEq

def zufSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o udruženjima i fondacijama",
    gazette := "Službene novine Federacije BiH 45/02", article := "čl. 11 st. 1" }

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

def covenantSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima",
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (text read: UN Mission in Kosovo, Bosnian translation)", article }

/-- `Holds`: forbidding this group to found an association is necessary in a democratic society for an aim of čl. 11 st. 2. -/
def necessary : OpenTerm Group :=
  { term := "neohodan u demokratskom društvu", source := conventionSource "čl. 11 st. 2"
    decidedBy := "the court, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the article lists the aims and leaves the weighing of the ban against them to the court" }

/-- The same under the Covenant. -/
def necessaryCovenant : OpenTerm Group :=
  { term := "potrebna u demokratskom društvu", source := covenantSource "čl. 22 st. 2"
    decidedBy := "the court; internationally the Human Rights Committee"
    why := "the article lists the aims and leaves the weighing of the ban against them to whoever applies it" }

/-- Čl. 11 st. 1 (quoted above). Condition: fewer than three of the founders are citizens, settled in the Federation or resident there for more than a year. Compliant: they do not found an association. -/
def ban : Norm Group Conduct :=
  { source := zufSource
    scope := fun s => (s.founders.filter Founder.qualified).length < 3
    deontic := .duty fun _ c => c ≠ .found }

/-- Convention čl. 11 st. 1 with čl. 1 (quoted above). Conditions: several persons ('s drugima') under the jurisdiction of BiH. Exceptions: a limit necessary in a democratic society (st. 2); political activity where a founder is foreign (čl. 16).
Allowed: to act together and to found an association. Priority over all other law: Ustav BiH čl. II st. 2, 'Ovi akti imaju prioritet nad svim ostalim zakonima.' -/
def freedom : Norm Group Conduct :=
  { source := conventionSource "čl. 11"
    scope := fun s => 2 ≤ s.founders.length ∧ s.inBiH = true
    exceptions := [
      { source := conventionSource "čl. 11 st. 2", holds := fun s => necessary.Holds s },
      { source := conventionSource "čl. 16", holds := fun s => s.political = true ∧ ∃ f ∈ s.founders, f.citizen = false }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .permission fun _ c => c = .informal ∨ c = .found }

/-- Covenant čl. 22 with čl. 2 st. 1 (quoted above). It has no article on the political activity of foreigners.
Priority over the Federation's legislation: Ustav Federacije BiH čl. VII.3, 'U slučaju nesaglasnosti međunarodnog ugovora, odnosno sporazuma i zakonodavstva, preovladava međunarodni ugovor, odnosno sporazum.' -/
def covenantFreedom : Norm Group Conduct :=
  { source := covenantSource "čl. 22"
    scope := fun s => 2 ≤ s.founders.length ∧ s.inBiH = true
    exceptions := [{ source := covenantSource "čl. 22 st. 2", holds := fun s => necessaryCovenant.Holds s }]
    outranks := fun src => src.jurisdiction = .fbih ∧ src.rank ≠ .constitution
    deontic := .permission fun _ c => c = .informal ∨ c = .found }

def newcomer : Founder := { citizen := false, settled := false, months := 11 }

/-- Three foreigners, eleven months in the Federation, want to found a chess club. -/
def witness : Group := { founders := [newcomer, newcomer, newcomer], inBiH := true, political := false }

theorem ban_applies : ban.applies witness :=
  Norm.applies_of_no_exceptions rfl (by show ([newcomer, newcomer, newcomer].filter Founder.qualified).length < 3; decide)

theorem freedom_applies (h : ¬ necessary.Holds witness) : freedom.applies witness := by
  refine ⟨⟨by decide, rfl⟩, ?_⟩
  intro e he
  simp only [freedom, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact h
  · exact fun hf => Bool.noConfusion hf.1

theorem covenant_applies (h : ¬ necessaryCovenant.Holds witness) : covenantFreedom.applies witness := by
  refine ⟨⟨by decide, rfl⟩, ?_⟩
  intro e he
  simp only [covenantFreedom, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact h

/-- The witness in words: three foreigners who have lived lawfully in Sarajevo for eleven months want to found a chess club. None of them is a citizen, settled, or resident for more than a year, so čl. 11 st. 1 does not let them found it.
If that ban is not necessary in a democratic society in their case, čl. 11 of the Convention lets them. The two norms stand in different legal orders and neither yields. -/
theorem conflict (h : ¬ necessary.Holds witness) : GenuineConflict ban freedom :=
  ⟨witness, ⟨ban_applies, freedom_applies h, .found, Or.inr rfl, fun hc => hc rfl⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The same against the Covenant. -/
theorem conflict_covenant (h : ¬ necessaryCovenant.Holds witness) : GenuineConflict ban covenantFreedom :=
  ⟨witness, ⟨ban_applies, covenant_applies h, .found, Or.inr rfl, fun hc => hc rfl⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The Convention (Ustav BiH čl. II st. 2) and the Covenant (Ustav Federacije BiH čl. VII.3) are the norms to apply; that does not cure the ban. -/
theorem freedom_superior : PrevailsBy .superior freedom ban ∧ PrevailsBy .superior covenantFreedom ban :=
  ⟨⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩, ⟨Or.inr (Or.inr ⟨rfl, fun h => Rank.noConfusion h⟩), fun h => h⟩⟩

/-! ## Controls -/

/-- If the ban is necessary in a democratic society in the case, nothing collides there. -/
theorem no_collision_if_necessary (s : Group) (h : necessary.Holds s) : ¬ Collide ban freedom s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

theorem no_collision_covenant_if_necessary (s : Group) (h : necessaryCovenant.Holds s) : ¬ Collide ban covenantFreedom s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- Nor under the Convention where a foreigner wants to found a political association (čl. 16). -/
theorem no_collision_if_political (s : Group) (h : s.political = true) (hf : ∃ f ∈ s.founders, f.citizen = false) :
    ¬ Collide ban freedom s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self _ _), h, hf⟩

/-- Three qualified founders, foreigners included, are free to found it. -/
theorem qualified_may (s : Group) (h : 3 ≤ (s.founders.filter Founder.qualified).length) : ¬ ban.applies s :=
  fun ha => Nat.not_lt.mpr h ha.1

/-- The limit is 'duže od jedne godine': twelve months are not enough, thirteen are. -/
theorem year_boundary :
    Founder.qualified { citizen := false, settled := false, months := 12 } = false ∧
    Founder.qualified { citizen := false, settled := false, months := 13 } = true := by decide

/-- The reading not taken: čl. 11 st. 1 names founders by way of example and forbids no one. -/
def listOpen : Norm Group Conduct := { ban with deontic := .duty fun _ _ => True }

theorem no_collision_if_list_open (s : Group) : ¬ Collide listOpen freedom s :=
  fun ⟨_, _, _, _, hn⟩ => hn trivial

/-- The reading not taken: the freedom covers acting together, not founding a legal person. -/
def informalOnly : Norm Group Conduct := { freedom with deontic := .permission fun _ c => c = .informal }

theorem no_collision_if_informal_only (s : Group) : ¬ Collide ban informalOnly s :=
  fun ⟨_, _, _, hp, hn⟩ => hn fun hc => Conduct.noConfusion (hp.symm.trans hc)

end BihLaw.Findings.Bih3374
