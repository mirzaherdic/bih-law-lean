import BihLaw.Defeasible

/-!
# BIH-3682, cross-check (MH-2544)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

Permission to marry in the Federation. Zakon o vanparničnom postupku (ZVP) čl. 16 st. 3, added by 73/05, lets a judicial
associate conduct the proceedings and decide. Porodični zakon (PZ) čl. 313 has a single judge decide and leaves the
associate the taking of statements outside a hearing.

What decides the finding is the clause of PZ čl. 312 (and 268 st. 2): the ZVP applies 'ako ovim Zakonom nije drukčije
određeno'. `conflict` reads it as a priority clause of the earlier law. The later law points the other way, and it names
this very proceeding. Controls:

* `settled_without_clause`: without the clause the later ZVP would prevail;
* `no_conflict_if_exception`: if the clause took the matter out of čl. 16 st. 3, nothing would collide; but then the item
  'dozvole za zaključivanje braka' would never apply (`exception_empties_item`);
* `no_conflict_if_only_against_panel`: nothing collides if čl. 313 st. 1 only excluded a panel.
-/

namespace BihLaw.Findings.Bih3682CrossCheck

/-- The subject of the non-contentious proceedings. -/
inductive Matter where
  /-- 'dozvole za zaključivanje braka' (ZVP čl. 16 st. 3, 74; PZ čl. 11 st. 2, 14 st. 2, 15 st. 2) -/
  | marriagePermission
  /-- another matter the PZ sends to these proceedings (e.g. čl. 141 st. 3, 153, 154) and ZVP čl. 16 st. 3 does not name -/
  | otherFamily
  /-- another matter named in ZVP čl. 16 st. 3 (declaration of death, estate, common things, boundaries, deposit) -/
  | otherNamed
  /-- any other matter -/
  | other
  deriving DecidableEq

/-- A non-contentious case. -/
structure Case where
  matter : Matter
  /-- 'u prvom stepenu' -/
  firstInstance : Bool
  /-- 'u predmetima koje mu dodijeli predsjednik suda' (Zakon o sudovima u FBiH čl. 43 st. 2) -/
  assignedToAssociate : Bool

/-- What is done in the case. -/
inductive Conduct where
  | judgeDecides
  | associateDecides
  /-- PZ čl. 313 st. 2 -/
  | associateRecordsStatementOutsideHearing
  deriving DecidableEq

/-- PZ čl. 268 st. 1: 'predmetima u odnosima roditelja i djece, bračnim i drugim predmetima koji se uređuju ovim Zakonom'. -/
def Matter.family : Matter → Prop
  | .marriagePermission | .otherFamily => True
  | .otherNamed | .other => False

/-- The list of ZVP čl. 16 st. 3. Its last item ('u drugim postupcima, ako je to propisano posebnim zakonom') adds nothing
for family matters: the PZ has no such provision. -/
def Matter.named : Matter → Prop
  | .marriagePermission | .otherNamed => True
  | .otherFamily | .other => False

def zvpAct : String := "Zakon o vanparničnom postupku"

/-- ZVP čl. 16 st. 3: 'U postupcima … dozvole za zaključivanje braka, … može postupati i odlučivati stručni suradnik.'
St. 1 makes it a rule of the first instance; the case must be assigned to the associate (Zakon o sudovima čl. 43 st. 2).
St. 3 is of 73/05 (28. 12. 2005), in force the next day. -/
def associate : Norm Case Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := zvpAct,
        gazette := "Službene novine Federacije BiH 2/98, 39/04, 73/05, 11/21", article := "čl. 16 st. 3" }
    enacted := 20051229
    scope := fun s => s.matter.named ∧ s.firstInstance = true ∧ s.assignedToAssociate = true
    deontic := .permission fun _ c => c = .associateDecides }

/-- PZ čl. 313 without its priority clause: st. 1 'U vanparničnom postupku u prvom stepenu odlučuje sudija pojedinac.'
St. 2 'Izjave učesnika u postupku, date van ročišta, može na zapisnik uzeti i stručni saradnik.' St. 2 says what the
associate may do beside the judge, so st. 1 leaves the decision to the judge. In force 28. 6. 2005. -/
def judgeBare : Norm Case Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Porodični zakon Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)",
        article := "čl. 313" }
    enacted := 20050628
    scope := fun s => s.matter.family ∧ s.firstInstance = true
    deontic := .duty fun _ c => c ≠ .associateDecides }

/-- With PZ čl. 312: 'Vanparnični postupak provodi se prema odredbama Zakona o vanparničnom postupku, ako ovim Zakonom nije
drukčije određeno' (the same in čl. 268 st. 2). -/
def judge : Norm Case Conduct :=
  { judgeBare with overrides := fun src => src.act = zvpAct }

/-- A person of seventeen asks for permission to marry; the president of the court assigned the case to an associate. -/
def request : Case := { matter := .marriagePermission, firstInstance := true, assignedToAssociate := true }

theorem collide_bare : Collide associate judgeBare request :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨trivial, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨trivial, rfl⟩,
    .associateDecides, rfl, fun h => h rfl⟩

theorem collide : Collide associate judge request :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨trivial, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨trivial, rfl⟩,
    .associateDecides, rfl, fun h => h rfl⟩

theorem later : PrevailsBy .posterior associate judge := ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem clause : PrevailsBy .express judge associate := .inr ⟨rfl, rfl, rfl⟩

/-- The associate may decide on the request under ZVP čl. 16 st. 3 and may not under PZ čl. 313. The PZ claims priority over
the ZVP; the ZVP's provision is the later one. The rules point opposite ways. -/
theorem conflict : GenuineConflict associate judge :=
  ⟨request, collide, fun h => h.2 .express clause, fun h => h.2 .posterior later⟩

/-- The item 'dozvole za zaključivanje braka' taken as a rule of its own, so strictly narrower than čl. 313: the clause and
the later date still point opposite ways. -/
def associateItem : Norm Case Conduct :=
  { associate with
    scope := fun s => s.matter = .marriagePermission ∧ s.firstInstance = true ∧ s.assignedToAssociate = true }

theorem conflict_item : GenuineConflict associateItem judge :=
  ⟨request,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨trivial, rfl⟩,
      .associateDecides, rfl, fun h => h rfl⟩,
    fun h => h.2 .express (.inr ⟨rfl, rfl, rfl⟩),
    fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- Control: without PZ čl. 312 the later ZVP provision prevails. -/
theorem settled_without_clause : Settled associate judgeBare := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact (hp.2.2.1 ⟨.otherFamily, true, true⟩ ⟨trivial, rfl⟩).1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (show ¬ Rank.law.Above Rank.law by decide)
    · exact absurd h (show Rank.law ≠ Rank.constitution by decide)
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- The other reading: PZ čl. 312, with ZVP čl. 2 st. 1 (the general provisions apply 'ako nije drugačije određeno'), takes
family cases out of čl. 16 st. 3. -/
def associateExcept : Norm Case Conduct :=
  { associate with
    exceptions := [{ source := { judgeBare.source with article := "čl. 312" }, holds := fun s => s.matter.family }] }

/-- Control: on that reading no case is governed by both. -/
theorem no_conflict_if_exception : ¬ GenuineConflict associateExcept judge := by
  intro ⟨s, h⟩
  exact not_genuine_of_defeated (.inl ⟨_, List.mem_singleton.2 rfl, h.1.2.1.1.1⟩) h

/-- But then čl. 16 st. 3 never governs a permission to marry, though it names it. -/
theorem exception_empties_item (s : Case) (h : s.matter = .marriagePermission) : ¬ associateExcept.applies s :=
  Norm.not_applies_of_defeated ⟨_, List.mem_singleton.2 rfl, by show s.matter.family; rw [h]; trivial⟩

/-- Control: if čl. 313 st. 1 only said that no panel sits, it would forbid none of these acts. -/
theorem no_conflict_if_only_against_panel :
    ¬ GenuineConflict associate { judge with deontic := .duty fun _ _ => True } := by
  intro ⟨_, ⟨_, _, _, _, h⟩, _⟩
  exact h trivial

end BihLaw.Findings.Bih3682CrossCheck
