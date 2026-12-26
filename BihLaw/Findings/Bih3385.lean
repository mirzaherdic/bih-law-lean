import BihLaw.Defeasible

/-!
# BIH-3385: a foreigner may organise or speak at a peaceful assembly in Kanton Sarajevo only after approval (KS Zakon o javnom okupljanju čl. 18 st. 1, 2) vs everyone's freedom of peaceful assembly (European Convention čl. 11 and 14, Covenant čl. 21)

Formalized in MH-2378. Each theorem rests on one open term.

**The cantonal law** (Službene novine Kantona Sarajevo 32/09, 11/11):
* čl. 18 st. 1: 'Strane fizičke i pravne osobe mogu organizovati mirno okupljanje, odnosno istupati na javnom skupu, samo nakon podnošenja zahtjeva i izdavanja odobrenja nadležnog policijskog organa.' St. 2: 'Zahtjev … podnosi se najkasnije pet dana
  prije početka mirnog okupljanja, odnosno istupanja na javnom skupu.' St. 3: it is refused on the grounds of čl. 16.
* No exception for residents, for the subject of the speech or for a late invitation. A citizen speaks without asking anyone, and to organise gives only a notice (čl. 10 st. 1), up to 48 hours before for especially justified reasons (st. 4).
  Čl. 18 has no such shorter time. The witness, invited the day before, is late even if čl. 10 st. 4 were applied by analogy (`late_on_both_readings`).
* Čl. 35 st. 1 f and st. 4 fine the organiser who organises or speaks without approval. A speaker who is not the organiser is not named there; the speech is still not allowed.
* The state law on foreigners says nothing on assemblies.

**The Convention** (Bosnian translation of the Council of Europe), čl. 11 st. 1: 'Svako ima pravo na slobodu mirnog okupljanja'; st. 2: 'Ova prava neće biti ograničena izuzev na način propisan zakonom i koji je neohodan u demokratskom društvu
u interesu …'; čl. 1: 'svim licima pod svojom jurisdikcijom'; čl. 14: 'bez diskriminacije po bilo kojoj osnovi, kao što su … nacionalno ili socijalno porijeklo, … ili drugi status'. Čl. 16 lets a state limit the political activity of foreigners; the
Court applies it only to 'activities that directly affect the political process' (Perinçek v. Switzerland, Grand Chamber, 27510/08, § 122). The witness speaks on a playground.
**The Covenant**, čl. 21: only limits 'koja su potrebna u jednom demokratskom društvu'; it has no such article on foreigners, so it reaches political assemblies too (`conflict_covenant`).
The English texts say the same ('Everyone', 'necessary in a democratic society', 'national or social origin … or other status').
Speaking is read as part of the assembly: how its message is expressed, 'by way of speeches' among others, belongs to the freedom (Lashmankin and Others v. Russia, 57818/09, § 405).

**The open terms.** Whether an approval for foreigners alone is necessary, and whether it is discrimination, is for the courts; that the rule is fixed proves nothing by itself. For the hypotheses speak: 'citizens and non-citizens alike' have the right
(General Comment 37, § 5); 'There shall be no discrimination between aliens and citizens in the application of these rights' (General Comment 15, § 7); a system of approval must work like one of notice (General Comment 37, § 73). Against them:
approval may be refused only on the grounds that ban any assembly, and a state may want to know who speaks. No judgment on such a rule was found.

**An approval is no ban** for one who can still ask for it: the law leaves that way open (`approval_open_in_time`). For the witness it is closed, and only silence honours čl. 18 (`only_silence_when_late`).
-/

namespace BihLaw.Findings.Bih3385

open BihLaw

/-- A person who wants to organise a peaceful assembly in Kanton Sarajevo, or to speak at a public gathering there. -/
structure Appearance where
  /-- 'strana fizička ili pravna osoba' -/
  foreign : Bool
  /-- the gathering is a 'mirno okupljanje' -/
  peaceful : Bool
  /-- the appearance is a political activity -/
  political : Bool
  /-- hours left until the start when the person learns of it -/
  hoursLeft : Nat
  deriving Repr, DecidableEq

inductive Conduct where
  | silent
  /-- organises or speaks without having asked for approval -/
  | withoutApproval
  /-- asks in time, gets the approval, then organises or speaks -/
  | withApproval
  deriving Repr, DecidableEq

def ksSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službene novine Kantona Sarajevo 32/09, 11/11", article := "čl. 18 st. 1, 2" }

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

def covenantSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima",
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (text read: UN Mission in Kosovo, Bosnian translation)", article }

/-- `Holds`: forbidding this appearance without approval is necessary in a democratic society for an aim of čl. 11 st. 2. -/
def necessary : OpenTerm Appearance :=
  { term := "neohodan u demokratskom društvu", source := conventionSource "čl. 11 st. 2"
    decidedBy := "the court, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the article lists the aims and leaves the weighing of the restriction against them to the court" }

/-- The same under the Covenant. -/
def necessaryCovenant : OpenTerm Appearance :=
  { term := "potrebna u jednom demokratskom društvu", source := covenantSource "čl. 21"
    decidedBy := "the court; internationally the Human Rights Committee"
    why := "the article lists the aims and leaves the weighing of the restriction against them to whoever applies it" }

/-- `Holds`: to ask approval of this person and not of a citizen in the same position is discrimination: citizenship is a ground of čl. 14, and the difference has no sufficient reason. -/
def discrimination : OpenTerm Appearance :=
  { term := "bez diskriminacije", source := conventionSource "čl. 14"
    decidedBy := "the court, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the text names grounds and does not say when a difference has a sufficient reason" }

/-- Čl. 18 st. 1 and 2 (quoted above). Condition: a foreign person. Compliant: silence, or an approval asked for at least five days (120 hours) before. -/
def approvalRule : Norm Appearance Conduct :=
  { source := ksSource
    scope := fun s => s.foreign = true
    deontic := .duty fun s c => c = .silent ∨ (c = .withApproval ∧ 120 ≤ s.hoursLeft) }

/-- Convention čl. 11 with čl. 1 (quoted above). Condition: a peaceful assembly. Exceptions: a limit necessary in a democratic society (st. 2); political activity of foreigners (čl. 16). Allowed: to organise it or speak at it, approval or not.
Priority over all other law: Ustav BiH čl. II st. 2, 'Ovi akti imaju prioritet nad svim ostalim zakonima.' -/
def freedom : Norm Appearance Conduct :=
  { source := conventionSource "čl. 11"
    scope := fun s => s.peaceful = true
    exceptions := [
      { source := conventionSource "čl. 11 st. 2", holds := fun s => necessary.Holds s },
      { source := conventionSource "čl. 16", holds := fun s => s.foreign = true ∧ s.political = true }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .permission fun _ c => c ≠ .silent }

/-- Covenant čl. 21 with čl. 2 st. 1 (quoted above). No priority clause is claimed for it: Ustav BiH čl. II st. 2 names the Convention only. -/
def covenantFreedom : Norm Appearance Conduct :=
  { source := covenantSource "čl. 21"
    scope := fun s => s.peaceful = true
    exceptions := [{ source := covenantSource "čl. 21", holds := fun s => necessaryCovenant.Holds s }]
    deontic := .permission fun _ c => c ≠ .silent }

/-- Convention čl. 14 with čl. 11 (quoted above). Conditions: a peaceful assembly; the cantonal rule would not reach a citizen in the same position; that difference is discrimination. Exception: čl. 16. Allowed: what the citizen may do. -/
def equalFreedom : Norm Appearance Conduct :=
  { source := conventionSource "čl. 14, čl. 11"
    scope := fun s => s.peaceful = true ∧ ¬ approvalRule.applies { s with foreign := false } ∧ discrimination.Holds s
    exceptions := [{ source := conventionSource "čl. 16", holds := fun s => s.foreign = true ∧ s.political = true }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .permission fun _ c => c ≠ .silent }

/-- A foreigner asked the day before to say a few words for a playground. -/
def witness : Appearance := { foreign := true, peaceful := true, political := false, hoursLeft := 24 }

/-- The same person, asked to speak at an assembly against a bill. -/
def politicalWitness : Appearance := { witness with political := true }

theorem rule_applies (s : Appearance) (h : s.foreign = true) : approvalRule.applies s :=
  Norm.applies_of_no_exceptions rfl h

/-- A citizen needs no approval. -/
theorem citizen_free (s : Appearance) : ¬ approvalRule.applies { s with foreign := false } :=
  fun ha => Bool.noConfusion ha.1

theorem freedom_applies (h : ¬ necessary.Holds witness) : freedom.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [freedom, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact h
  · exact fun hf => Bool.noConfusion hf.2

theorem covenant_applies (s : Appearance) (hp : s.peaceful = true) (h : ¬ necessaryCovenant.Holds s) : covenantFreedom.applies s := by
  refine ⟨hp, ?_⟩
  intro e he
  simp only [covenantFreedom, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact h

theorem equal_applies (h : discrimination.Holds witness) : equalFreedom.applies witness := by
  refine ⟨⟨rfl, citizen_free witness, h⟩, ?_⟩
  intro e he
  simp only [equalFreedom, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun hf => Bool.noConfusion hf.2

/-- To speak without approval is never what čl. 18 asks. -/
theorem without_approval_breaks (s : Appearance) : ¬ (Conduct.withoutApproval = .silent ∨ (Conduct.withoutApproval = .withApproval ∧ 120 ≤ s.hoursLeft)) :=
  fun h => h.elim (fun h => Conduct.noConfusion h) (fun h => Conduct.noConfusion h.1)

/-- The witness in words: a foreigner with permanent residence in Sarajevo is asked on Friday to say a few words on Saturday at a peaceful assembly for a playground, which citizens have notified in time. Čl. 18 lets them speak only after an approval asked for
five days before, so they must be silent; a citizen beside them may speak. If that is not necessary in a democratic society in this case, čl. 11 of the Convention lets them speak. The norms stand in different legal orders and neither yields. -/
theorem conflict (h : ¬ necessary.Holds witness) : GenuineConflict approvalRule freedom :=
  ⟨witness, ⟨rule_applies witness rfl, freedom_applies h, .withoutApproval, fun hc => Conduct.noConfusion hc, without_approval_breaks witness⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The same against the Covenant, also where the assembly is political. -/
theorem conflict_covenant (h : ¬ necessaryCovenant.Holds witness ∨ ¬ necessaryCovenant.Holds politicalWitness) : GenuineConflict approvalRule covenantFreedom := by
  have key : ∀ s : Appearance, s.foreign = true → s.peaceful = true → ¬ necessaryCovenant.Holds s → GenuineConflict approvalRule covenantFreedom :=
    fun s hf hp hn => ⟨s, ⟨rule_applies s hf, covenant_applies s hp hn, .withoutApproval, fun hc => Conduct.noConfusion hc, without_approval_breaks s⟩,
      unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩
  exact h.elim (key witness rfl rfl) (key politicalWitness rfl rfl)

/-- The same against čl. 14 of the Convention, if the difference by citizenship is discrimination. -/
theorem conflict_discrimination (h : discrimination.Holds witness) : GenuineConflict approvalRule equalFreedom :=
  ⟨witness, ⟨rule_applies witness rfl, equal_applies h, .withoutApproval, fun hc => Conduct.noConfusion hc, without_approval_breaks witness⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The Convention is the norm to apply (Ustav BiH čl. II st. 2); that does not cure the rule. -/
theorem freedom_superior : PrevailsBy .superior freedom approvalRule ∧ PrevailsBy .superior equalFreedom approvalRule :=
  ⟨⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩, ⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩⟩

/-! ## Controls -/

/-- If the restriction is necessary in a democratic society in the case, nothing collides there. -/
theorem no_collision_if_necessary (s : Appearance) (h : necessary.Holds s) : ¬ Collide approvalRule freedom s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

theorem no_collision_covenant_if_necessary (s : Appearance) (h : necessaryCovenant.Holds s) : ¬ Collide approvalRule covenantFreedom s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- If the difference by citizenship is no discrimination, čl. 14 adds nothing. -/
theorem no_collision_if_no_discrimination (s : Appearance) (h : ¬ discrimination.Holds s) : ¬ Collide approvalRule equalFreedom s :=
  fun hc => h hc.2.1.1.2.2

/-- Nothing collides under the Convention where the appearance is political (čl. 16). -/
theorem no_collision_if_political (s : Appearance) (h : s.political = true) : ¬ Collide approvalRule freedom s :=
  fun hc =>
    have hd : freedom.Defeated s := ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self _ _), hc.1.1, h⟩
    not_collide_of_defeated_right hd hc

/-- With less than five days left, only silence honours čl. 18. -/
theorem only_silence_when_late (s : Appearance) (hl : s.hoursLeft < 120) (c : Conduct)
    (h : c = .silent ∨ (c = .withApproval ∧ 120 ≤ s.hoursLeft)) : c = .silent :=
  h.elim id fun h => absurd h.2 (Nat.not_le.mpr hl)

/-- With five days or more, the way through an approval is open. -/
theorem approval_open_in_time (s : Appearance) (h : 120 ≤ s.hoursLeft) :
    Conduct.withApproval = .silent ∨ (Conduct.withApproval = .withApproval ∧ 120 ≤ s.hoursLeft) := Or.inr ⟨rfl, h⟩

/-- The witness is late under čl. 18 st. 2 (120 hours) and under the 48 hours of čl. 10 st. 4. -/
theorem late_on_both_readings : witness.hoursLeft < 120 ∧ witness.hoursLeft < 48 := by decide

/-- The reading not taken: the freedom is met wherever an approval can still be asked for. -/
def approvalEnough : Norm Appearance Conduct := { freedom with deontic := .permission fun s c => c = .withApproval ∧ 120 ≤ s.hoursLeft }

theorem no_collision_if_approval_enough (s : Appearance) : ¬ Collide approvalRule approvalEnough s :=
  fun ⟨_, _, _, hp, hn⟩ => hn (Or.inr hp)

end BihLaw.Findings.Bih3385
