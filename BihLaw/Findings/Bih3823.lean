import BihLaw.Defeasible

/-!
# BIH-3823: copy of one's own file over ten pages: only after payment (RS Zakon o slobodi pristupa informacijama čl. 14 st. 2, 16) vs the first copy of one's own data is free (state Zakon o zaštiti ličnih podataka čl. 14 st. 5, 17 st. 3)

Formalized in MH-2488; corrected after the cross-check (MH-2569): 'očito neosnovani ili pretjerani' is a second open term, and the time of čl. 116 st. 2 includes its last day, 8. 3. 2027.

**The law of Republika Srpska** (20/01):
* čl. 14 st. 2 б: the letter that grants access tells the applicant 'да се умножавање подносиоцу захтјева обезбјеђује након извршене уплате', or encloses the copy 'када се она обезбјеђује бесплатно у смислу члана 16.'
* čl. 16: 'Накнаде се наплаћују само за стварни трошак умножавања … За стандардну величину фотокопија, првих десет страна се не наплаћује.'
* čl. 11 st. 3 covers requests for one's own personal information; no article frees them from the cost.

**The state law** (12/25):
* čl. 17 st. 3: 'Kontrolor podataka osigurava kopiju ličnog podatka koji se obrađuje. Za sve dodatne kopije koje zatraži nosilac podataka, kontrolor podataka može naplatiti opravdanu naknadu na osnovu administrativnih troškova.'
* čl. 14 st. 5: 'sva komunikacija i djelovanja iz čl. 17. do 24. ovog zakona … pružaju se bez naknade'; for requests 'očito neosnovani ili pretjerani' a fee for copying may be charged or the request refused.
* čl. 4 tač. h, i: a public body at any level of government is a controller. Čl. 5 st. 1: automated processing, or data in a filing system.

**One request, both laws.** Čl. 53 st. 2: the state law 'primjenjuje se prilikom primjene propisa o slobodi pristupa informacijama u Bosni i Hercegovini'. Čl. 17 asks for no form and no citation, and čl. 14 st. 2 has the controller
make the exercise of the right easier. So whoever asks a body under the access law for a copy of the data on themselves also uses čl. 17. An inference: `no_collision_if_must_name_law` is the other reading.

**Copy of the data, not of the paper.** Čl. 17 st. 3 gives a copy of the data. `dataPages` is therefore the number of pages a full and faithful copy of the person's own data takes, not the size of the file. If it takes no more than ten,
nothing collides (`no_collision_up_to_ten_pages`).

**Before March 2027.** Čl. 116 st. 1 ('Odredbe drugih zakona … uskladit će se … u roku od dvije godine') is an order to lawmakers and suspends nothing (`docs/method/conflicts.md`). St. 2 gives controllers that time for processing already begun:
`alignment`, an exception until 8. 3. 2027. The witness's file was opened after the state law applied (5. 10. 2025, čl. 120). `conflict_after_alignment` has an older file and a day after the time ran out.

**The open terms.** Čl. 14 st. 5: whether a request is manifestly unfounded or excessive is for the controller to prove (st. 6); the theorem supposes that a first request for one's own file is not. Čl. 25 st. 1 lets a special law restrict čl. 14 to 24 where this is 'neophodna i proporcionalna mjera u demokratskom društvu' for a listed aim, among them an important financial interest. Whether a charge for copying is one is for
the Agency and the courts; the theorem supposes that it is not. The access law names no such aim and has none of the contents of čl. 25 st. 2.

**Priority.** An entity law against a state law: *specialis* and *posterior* do not reach across legal orders, and neither text gives way. Čl. 25 st. 1 of
the access law puts it before 'других Закона који су на снази у Републици Српској'. An entity's law cannot give itself priority over a state law, and the framework gives such a clause effect only within one legal order: it is left out of
`overrides`. Čl. 25 st. 2 leaves rights under other laws untouched, but names only court procedure, professional privilege and administrative fees.
-/

namespace BihLaw.Findings.Bih3823

open BihLaw

/-- A request to a public body for a copy, made under the access law. -/
structure Request where
  /-- the day, YYYYMMDD -/
  day : Nat
  /-- the body had begun this processing before the state law applied (čl. 116 st. 2) -/
  begunBefore : Bool
  /-- made by the person the data are about, in due form and with proof of identity (access law čl. 11 st. 2, 3) -/
  ownData : Bool
  /-- the request also names čl. 17 of the state law -/
  namesDataLaw : Bool
  /-- access is granted: no exception of the access law -/
  granted : Bool
  /-- standard pages a full and faithful copy of the person's own data takes on paper -/
  dataPages : Nat
  /-- the data are processed automatically or are in a filing system (state law čl. 5 st. 1) -/
  filingSystem : Bool
  /-- copies of the same data already given to the person -/
  earlierCopies : Nat
  /-- processing by a competent authority for criminal matters (state law čl. 5 st. 3) -/
  crimePurpose : Bool
  /-- the copy would harm the rights of others (state law čl. 17 st. 4) -/
  harmsOthers : Bool
  /-- a special law derogates for research, statistics or archives (state law čl. 56 st. 4, 5) -/
  archiveDerogation : Bool
  deriving Repr

/-- What the body does. -/
structure Handling where
  /-- it hands over the whole copy -/
  fullCopy : Bool
  /-- the person has paid the cost of copying first -/
  paid : Bool
  deriving Repr

def accessLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о слободи приступа информацијама",
    gazette := "Službeni glasnik Republike Srpske 20/01", article }

def dataLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka", gazette := "Službeni glasnik BiH 12/25", article }

/-- `Holds`: charging this person for this copy is a restriction čl. 25 st. 1 admits. -/
def restriction : OpenTerm Request :=
  { term := "neophodnu i proporcionalnu mjeru u demokratskom društvu", source := dataLaw "čl. 25 st. 1"
    decidedBy := "the Personal Data Protection Agency of BiH and the courts"
    why := "the article lists the aims and leaves the weighing of the restriction against them to whoever applies it" }

/-- `Holds`: the request is manifestly unfounded or excessive, so that a fee may be charged or the request refused. -/
def excessive : OpenTerm Request :=
  { term := "očito neosnovani ili pretjerani", source := dataLaw "čl. 14 st. 5"
    decidedBy := "the controller, who bears the burden of proof (čl. 14 st. 6), then the Agency and the courts"
    why := "the article names repetition as an example and gives no measure" }

/-- Access law čl. 14 st. 2 with čl. 16 (quoted above). Conditions: access granted, more than ten standard pages. Compliant: the whole copy is not handed over before payment. The law makes no exception for one's own data. -/
def payFirst : Norm Request Handling :=
  { source := accessLaw "čl. 14 st. 2, čl. 16"
    scope := fun r => r.granted = true ∧ 10 < r.dataPages
    deontic := .duty fun _ h => h.fullCopy = true → h.paid = true }

def alignment : Exception Request :=
  { source := dataLaw "čl. 116 st. 2", holds := fun r => r.begunBefore = true ∧ r.day ≤ 20270308 }

def exceptions : List (Exception Request) :=
  [alignment,
   { source := dataLaw "čl. 25 st. 1", holds := fun r => restriction.Holds r },
   { source := dataLaw "čl. 14 st. 5", holds := fun r => excessive.Holds r },
   { source := dataLaw "čl. 5 st. 3", holds := fun r => r.crimePurpose = true },
   { source := dataLaw "čl. 17 st. 4", holds := fun r => r.harmsOthers = true },
   { source := dataLaw "čl. 56 st. 4, 5", holds := fun r => r.archiveDerogation = true }]

/-- State law čl. 17 st. 3 with čl. 14 st. 5 (quoted above). Conditions: the law applies (čl. 120), data in its field (čl. 5 st. 1), the person's own data, a first copy. Compliant: the whole copy, without payment. -/
def firstCopyFree : Norm Request Handling :=
  { source := dataLaw "čl. 14 st. 5, čl. 17 st. 3"
    scope := fun r => 20251005 ≤ r.day ∧ r.filingSystem = true ∧ r.ownData = true ∧ r.earlierCopies = 0
    exceptions := exceptions
    deontic := .duty fun _ h => h.fullCopy = true ∧ h.paid = false }

/-- A file opened in December 2025, asked for in June 2026; the person's own data fill sixty pages. -/
def witness : Request :=
  { day := 20260601, begunBefore := false, ownData := true, namesDataLaw := false, granted := true, dataPages := 60, filingSystem := true
    earlierCopies := 0, crimePurpose := false, harmsOthers := false, archiveDerogation := false }

/-- The same request for an older file, after the time of čl. 116 ran out. -/
def laterWitness : Request := { witness with day := 20270601, begunBefore := true }

theorem clash (r : Request) : Deontic.Clash payFirst.deontic firstCopyFree.deontic r :=
  fun _ hc => Bool.noConfusion ((hc.1 hc.2.1).symm.trans hc.2.2)

theorem unsettled : ¬ Settled payFirst firstCopyFree ∧ ¬ Settled firstCopyFree payFirst :=
  unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)

/-- The witness in words: a public body opens a file on a person in December 2025. In June 2026 that person asks for a copy for the first time, under the access law. A full copy of their data takes sixty pages. The access law has the body
hand over the copy only once the cost is paid; the state law has it give the first copy without charge. If the charge is no restriction čl. 25 st. 1 admits and the request is not excessive, the body cannot do both. -/
theorem conflict (h : ¬ restriction.Holds witness) (he : ¬ excessive.Holds witness) : GenuineConflict payFirst firstCopyFree := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, ⟨⟨by decide, rfl, rfl, rfl⟩, ?_⟩, clash _⟩, unsettled⟩
  intro e hm
  simp only [firstCopyFree, exceptions, List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl | rfl | rfl | rfl | rfl
  · simp [alignment, witness]
  · exact h
  · exact he
  all_goals simp [witness]

/-- After 8. 3. 2027 it does not matter when the file was opened. -/
theorem conflict_after_alignment (h : ¬ restriction.Holds laterWitness) (he : ¬ excessive.Holds laterWitness) : GenuineConflict payFirst firstCopyFree := by
  refine ⟨laterWitness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, ⟨⟨by decide, rfl, rfl, rfl⟩, ?_⟩, clash _⟩, unsettled⟩
  intro e hm
  simp only [firstCopyFree, exceptions, List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl | rfl | rfl | rfl | rfl
  · simp [alignment, laterWitness, witness]
  · exact h
  · exact he
  all_goals simp [laterWitness, witness]

/-! ## Controls -/

/-- If the charge is a restriction čl. 25 st. 1 admits, nothing collides. -/
theorem no_collision_if_restriction (r : Request) (h : restriction.Holds r) : ¬ Collide payFirst firstCopyFree r :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self _ _), h⟩

/-- Until 8. 3. 2027 nothing collides for processing begun before the state law applied. -/
theorem no_collision_during_alignment (r : Request) (hb : r.begunBefore = true) (hd : r.day ≤ 20270308) :
    ¬ Collide payFirst firstCopyFree r :=
  not_collide_of_defeated_right ⟨alignment, List.mem_cons_self _ _, hb, hd⟩

/-- Where a full copy of the data takes no more than ten pages, both laws give it free. -/
theorem no_collision_up_to_ten_pages (r : Request) (h : r.dataPages ≤ 10) : ¬ Collide payFirst firstCopyFree r :=
  fun hc => Nat.not_lt.mpr h hc.1.1.2

/-- Nor for a further copy. -/
theorem no_collision_for_further_copy (r : Request) (h : 0 < r.earlierCopies) : ¬ Collide payFirst firstCopyFree r :=
  fun hc => Nat.ne_of_gt h hc.2.1.1.2.2.2

/-- The reading not taken: čl. 17 is used only by a request that names it. -/
def onlyIfNamed : Norm Request Handling :=
  { firstCopyFree with scope := fun r => firstCopyFree.scope r ∧ r.namesDataLaw = true }

theorem no_collision_if_must_name_law (r : Request) (h : r.namesDataLaw = false) : ¬ Collide payFirst onlyIfNamed r :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

end BihLaw.Findings.Bih3823
