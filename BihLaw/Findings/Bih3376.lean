import BihLaw.Defeasible

/-!
# BIH-3376: an association fined again for late reports must be banned (FBiH Zakon o udruženjima i fondacijama čl. 44 st. 1 tač. 3) vs only limits necessary in a democratic society (European Convention čl. 11 st. 2, Covenant čl. 22 st. 2)

Formalized in MH-2376. The result rests on one open term for each treaty.

**The federal law** (Službene novine Federacije BiH 45/02):
* čl. 44 st. 1: 'Udruženju odnosno fondaciji zabranit će se rad: … 3) ako nakon prekršajnog kažnjavanja u povratu (član 50.) nastavi da djeluje.' St. 2: the prosecutor starts the procedure. Čl. 45 st. 1: the Supreme Court of the Federation or the
  cantonal court gives the judgment. 'Zabranit će se' is an order; the law offers no milder measure and no test of the weight of the misdemeanour.
* čl. 51 st. 1 tač. 3 fines an association 'ako … ne prijavi promjene podataka koje se upisuju u registar u roku od 30 dana'.

**The reference to čl. 50.** Čl. 50 lays down no misdemeanour: it is about public powers entrusted to associations. The only misdemeanours are in čl. 51. The law makes the same slip by one article elsewhere (čl. 48 cites čl. 46 for the supervision that is
in čl. 47). So čl. 51 is meant. Read literally, the ground is empty and nothing collides (`no_collision_if_reference_literal`).

**'Nastavi da djeluje'** has two readings:
* *goes on working* at all (`ban`). These are the plain words, but then tač. 2 (goes on with activities outside the statute after a repeated fine) would add nothing;
* *goes on working in the same breach* (`banNarrow`), which gives both points a use: tač. 2 for the misdemeanour of čl. 51 st. 1 tač. 1, tač. 3 for the others.
The question need not be settled: the witness, late again after the repeated fine, falls under both (`conflict`, `conflict_narrow`). The narrow reading does take out an association that has since kept to the law (`narrow_spares_reformed`).

**The Convention** (Bosnian translation of the Council of Europe), čl. 11 st. 1 and 2: the freedom of association 'neće biti ograničena izuzev na način propisan zakonom i koji je neohodan u demokratskom društvu u interesu …' (listed aims).
It binds the court directly: Ustav BiH čl. II st. 6 ('svi sudovi … primjenjuju ljudska prava i osnovne slobode na koje je ukazano u stavu 2'), and has priority over all other law (st. 2). **The Covenant**, čl. 22 st. 2: only limits 'koja su potrebna u
demokratskom društvu'; its čl. 2 st. 1 has the state respect the right. The English texts say the same.

**The open term.** Whether the ban is necessary in the case is for the court. The theorem supposes that it is not. The European Court of Human Rights decided a close case that way: Tebieti Mühafize Cemiyyeti and Israfilov v. Azerbaijan (37083/03),
§ 63 (dissolution 'should be applied only in exceptional circumstances of very serious misconduct') and § 82 (as the only sanction it 'could be applied indiscriminately without regard to the gravity of the breach'; a mere failure to respect rules on
internal management does not warrant it). There no fines existed; here fines come first, which speaks for the law, so the judgment supports the hypothesis and does not replace it.

**A court that reads the Convention into čl. 44** applies the higher norm (`necessity_superior`). That names the norm to apply and does not cure the order in čl. 44.
-/

namespace BihLaw.Findings.Bih3376

open BihLaw

/-- An association before the court on the prosecutor's motion to ban its work. -/
structure Case where
  /-- fined again for a misdemeanour of čl. 51 ('prekršajno kažnjavanje u povratu') -/
  finedAgain : Bool
  /-- fined again for a misdemeanour laid down in čl. 50 (there is none) -/
  finedAgainArt50 : Bool
  /-- it went on working after that -/
  continues : Bool
  /-- after that it again committed the breach it was fined for -/
  sameBreach : Bool
  /-- the prosecutor has moved for the ban (čl. 44 st. 2) -/
  motion : Bool
  deriving Repr

/-- Whether the court bans its work. -/
abbrev Bans := Bool

def zufSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o udruženjima i fondacijama",
    gazette := "Službene novine Federacije BiH 45/02", article := "čl. 44 st. 1 tač. 3, čl. 51 st. 1 tač. 3" }

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

def covenantSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima",
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (text read: UN Mission in Kosovo, Bosnian translation)", article }

/-- `Holds`: banning the work of this association is necessary in a democratic society for an aim of čl. 11 st. 2. -/
def necessary : OpenTerm Case :=
  { term := "neohodan u demokratskom društvu", source := conventionSource "čl. 11 st. 2"
    decidedBy := "the court, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the article lists the aims and leaves the weighing of the ban against them to the court" }

/-- The same under the Covenant. -/
def necessaryCovenant : OpenTerm Case :=
  { term := "potrebna u demokratskom društvu", source := covenantSource "čl. 22 st. 2"
    decidedBy := "the court; internationally the Human Rights Committee"
    why := "the article lists the aims and leaves the weighing of the ban against them to whoever applies it" }

/-- Čl. 44 st. 1 tač. 3 with st. 2 (quoted above), 'nastavi da djeluje' as going on working. Conditions: fined again under čl. 51, works on, the prosecutor has moved. Compliant: the court bans the work. -/
def ban : Norm Case Bans :=
  { source := zufSource
    scope := fun s => s.finedAgain = true ∧ s.continues = true ∧ s.motion = true
    deontic := .duty fun _ c => c = true }

/-- The same, 'nastavi da djeluje' as going on working in the same breach. -/
def banNarrow : Norm Case Bans :=
  { ban with scope := fun s => s.finedAgain = true ∧ s.continues = true ∧ s.sameBreach = true ∧ s.motion = true }

/-- Convention čl. 11 st. 2 (quoted above), a duty of the court by Ustav BiH čl. II st. 6: it does not ban an association. Exception: the ban is prescribed by law (it is) and necessary in a democratic society.
Priority over all other law: Ustav BiH čl. II st. 2, 'Ovi akti imaju prioritet nad svim ostalim zakonima.' -/
def onlyNecessary : Norm Case Bans :=
  { source := conventionSource "čl. 11"
    scope := fun s => s.motion = true
    exceptions := [{ source := conventionSource "čl. 11 st. 2", holds := fun s => necessary.Holds s }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun _ c => c = false }

/-- Covenant čl. 22 st. 2 with čl. 2 st. 1 (quoted above).
Priority over the Federation's legislation: Ustav Federacije BiH čl. VII.3, 'U slučaju nesaglasnosti međunarodnog ugovora, odnosno sporazuma i zakonodavstva, preovladava međunarodni ugovor, odnosno sporazum.' -/
def covenantOnlyNecessary : Norm Case Bans :=
  { source := covenantSource "čl. 22"
    scope := fun s => s.motion = true
    exceptions := [{ source := covenantSource "čl. 22 st. 2", holds := fun s => necessaryCovenant.Holds s }]
    outranks := fun src => src.jurisdiction = .fbih ∧ src.rank ≠ .constitution
    deontic := .duty fun _ c => c = false }

/-- A charity fined twice for late reports, late once more, otherwise lawful, before the court. -/
def witness : Case := { finedAgain := true, finedAgainArt50 := false, continues := true, sameBreach := true, motion := true }

theorem onlyNecessary_applies (h : ¬ necessary.Holds witness) : onlyNecessary.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [onlyNecessary, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact h

theorem covenant_applies (h : ¬ necessaryCovenant.Holds witness) : covenantOnlyNecessary.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [covenantOnlyNecessary, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact h

theorem clash (_s : Case) : ∀ c : Bans, ¬ (c = true ∧ c = false) :=
  fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)

/-- The witness in words: a charity was fined, and fined again, for reporting a new address later than 30 days. It then moved once more, reported this ten days late, and goes on with its lawful work under its statute. The prosecutor moves for a ban.
Čl. 44 st. 1 tač. 3 orders the court to ban its work. If the ban is not necessary in a democratic society in this case, čl. 11 st. 2 of the Convention forbids the court to do so. The norms stand in different legal orders and neither yields. -/
theorem conflict (h : ¬ necessary.Holds witness) : GenuineConflict ban onlyNecessary :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, onlyNecessary_applies h, clash witness⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The same case with 'nastavi da djeluje' read narrowly. -/
theorem conflict_narrow (h : ¬ necessary.Holds witness) : GenuineConflict banNarrow onlyNecessary :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, onlyNecessary_applies h, clash witness⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The same against the Covenant, on both readings. -/
theorem conflict_covenant (h : ¬ necessaryCovenant.Holds witness) :
    GenuineConflict ban covenantOnlyNecessary ∧ GenuineConflict banNarrow covenantOnlyNecessary :=
  ⟨⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, covenant_applies h, clash witness⟩,
      unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩,
    ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, covenant_applies h, clash witness⟩,
      unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩⟩

/-- The Convention (Ustav BiH čl. II st. 2) and the Covenant (Ustav Federacije BiH čl. VII.3) are the norms to apply; that does not cure the order to ban. -/
theorem necessity_superior : PrevailsBy .superior onlyNecessary ban ∧ PrevailsBy .superior covenantOnlyNecessary ban :=
  ⟨⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩, ⟨Or.inr (Or.inr ⟨rfl, fun h => Rank.noConfusion h⟩), fun h => h⟩⟩

/-! ## Controls -/

/-- If the ban is necessary in a democratic society in the case, nothing collides there. -/
theorem no_collision_if_necessary (s : Case) (h : necessary.Holds s) :
    ¬ Collide ban onlyNecessary s ∧ ¬ Collide banNarrow onlyNecessary s :=
  ⟨not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩, not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩⟩

theorem no_collision_covenant_if_necessary (s : Case) (h : necessaryCovenant.Holds s) :
    ¬ Collide ban covenantOnlyNecessary s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- The narrow reading spares an association that has kept to the law since the repeated fine; the wide one does not. -/
theorem narrow_spares_reformed (s : Case) (h : s.sameBreach = false) : ¬ banNarrow.applies s :=
  fun ha => Bool.noConfusion (h.symm.trans ha.1.2.2.1)

/-- The reading not taken: the reference to čl. 50 is meant literally. -/
def banLiteral : Norm Case Bans :=
  { ban with scope := fun s => s.finedAgainArt50 = true ∧ s.continues = true ∧ s.motion = true }

/-- Čl. 50 lays down no misdemeanour, so nobody is fined under it; then nothing collides. -/
theorem no_collision_if_reference_literal (s : Case) (h : s.finedAgainArt50 = false) :
    ¬ Collide banLiteral onlyNecessary s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.1)

/-- One fine is not enough. -/
theorem no_ban_after_one_fine (s : Case) (h : s.finedAgain = false) : ¬ ban.applies s :=
  fun ha => Bool.noConfusion (h.symm.trans ha.1.1)

end BihLaw.Findings.Bih3376
