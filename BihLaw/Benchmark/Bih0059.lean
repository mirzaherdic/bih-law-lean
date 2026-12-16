import BihLaw.Search

/-!
# BihLaw.Benchmark.Bih0059

MH-386 (Lexifina 8e), finite-case re-encoding 1 of 3: a certified permission conflict encoded afresh
from the corpus text into the finite-case search's permission adapter (`BihLaw.Search.MixedNorm`),
written before the existing modules of BIH-0059 were opened.

Acts read (`corpus/rs/zakon-o-radu`, `corpus/rs/pravilnik-o-vodjenju-evidencija-o-prisustvu-radnika-na-radu`):
Zakon o radu (Službeni glasnik Republike Srpske 1/16 … 59/26, amendments applied by hand, `meta.json`)
and the Minister's Pravilnik o vođenju evidencija o prisustvu radnika na radu (Službeni glasnik
Republike Srpske 40/16), adopted "На основу члана 67. став 8. Закона о раду" (preamble).

ZoR čl. 67 st. 4: "Poslodavac je dužan … kao i da vodi dnevnu evidenciju o prisustvu radnika na
radu." St. 5: "U evidenciji iz stava 4. ovog člana poslodavac je dužan da navede vrijeme početka i
završetka dnevnog rada radnika." St. 8: "Bliže uređenje načina vođenja evidencije o prisustvu radnika
na radu pravilnikom će propisati ministar." ZoR čl. 44 st. 1–2 (work outside the employer's premises:
remote work and work from home) and čl. 46 st. 1 (domestic staff) are kinds of employment; čl. 47
(registration of those contracts) says nothing about attendance records.

Pravilnik čl. 3 st. 1: "Евиденција о присуству радника на раду и одсуствима обавезно садржи сљедеће
податке: … 4) вријеме проведено на раду: 1. почетак рада - сат и минут, 2. вријеме завршетка рада -
сат и минут, …". čl. 6 st. 1: "Ако посебним прописом, колективним уговором или уговором о раду није
друкчије уређено, послодавац води податке о радном времену потребне за остваривање права из радног
односа и за раднике са којима има закључене уговоре о раду за обављање послова ван просторија
послодавца или уговоре о раду кућног помоћног особља." čl. 7: "Евиденција о присуству радника на
раду за раднике из члана 6. мора да садржи најмање сљедеће податке: 1) име и презиме радника; 2) датум
у мјесецу; 3) укупно дневно радно вријеме; …".

Kept explicit:
* situation: one worker, by category (outside the employer's premises, ZoR čl. 44; domestic staff,
  čl. 46; any other), and whether a special regulation, collective agreement or employment contract
  provides otherwise (Pravilnik čl. 6 st. 1, "није друкчије уређено"). Situation type restriction, the
  same for every norm: a worker to whom the Zakon o radu applies with no special law providing
  otherwise (ZoR čl. 2 st. 2–3: public-sector staff and foreign nationals "ako posebnim zakonom nije
  drugačije određeno"). It removes no case of the collision and enters no `Settled` proof (below).
* conduct: whether the worker's attendance record states the start and end time of daily work.
* norms: the law's duty (čl. 67 st. 4–5, every worker: stated); Pravilnik čl. 3 st. 1 tač. 4 podtač.
  1–2 (a duty, every worker: stated; the article itself names no category); čl. 7 with čl. 6 st. 1 as a
  **permission** for the workers of čl. 6: "најмање" with the total daily working time in place of the
  start and end, so a record without them is allowed (the value it allows is `false`). Reading: čl. 7
  is a minimum list that leaves out what čl. 3 makes obligatory, not a duty to omit the start and end.
* exceptions read article by article: Pravilnik čl. 6 st. 1 "Ако … није друкчије уређено" is an
  `Exception` to čl. 7 (čl. 7 reaches only "раднике из члана 6"). In the law "evidencij…" occurs in
  čl. 27 (unemployment register), 67 and 226 (statistics); čl. 67 st. 7 (shift and night work: the
  week organised "na drugi način") concerns the schedule, not the record. Pravilnik čl. 4 st. 1
  (the form may be adapted, "с тим да та евиденција мора да садржи све податке прописане чланом 3.
  став 1.") confirms čl. 3; čl. 4 st. 2 (no rubrics for night, field work, standby) does not touch
  the start and end. No exception to the law's duty.
* priority data: ZoR čl. 1 st. 1 "… ako posebnim zakonima nije drugačije određeno" is a `yields` clause
  towards other RS laws, not a bylaw (set so). No clause of the Pravilnik yields or overrides.

Results: over all six situations the search finds, for a remote worker and for domestic staff where
nothing provides otherwise, the law against čl. 7 and čl. 3 against čl. 7, both orders, and nothing
else. The law against čl. 7 is carried to `GenuineConflictAt` (law against bylaw,
`unsettled_of_rank_ne`). čl. 3 against čl. 7 is **settled**: one act, one rank, čl. 7's conditions
strictly narrower (`settled_specialis_within_act`), so the search's intra-Pravilnik entries are no
defect. Where a contract provides otherwise, čl. 7 is defeated (`exception_otherwise`). Repaired
control: čl. 7 tač. 3 as "почетак и завршетак рада" (a duty to state them) is verified clean over the
enumeration (`repaired`).
-/

namespace BihLaw.Benchmark.Bih0059

open BihLaw.Search

/-- The worker's category (ZoR čl. 44, čl. 46). -/
inductive Category where
  | outside
  | domestic
  | other
  deriving DecidableEq, Repr

/-- One worker (restriction in the header). -/
structure Worker where
  category : Category
  /-- A special regulation, collective agreement or employment contract provides otherwise
  (Pravilnik čl. 6 st. 1). -/
  otherwise : Bool
  deriving DecidableEq, Repr

def categories : Enumeration Category :=
  ⟨[.outside, .domestic, .other], fun k => by cases k <;> simp⟩

def allCases : Enumeration Worker :=
  (categories.prod Enumeration.bool).map (fun p => ⟨p.1, p.2⟩) (fun ⟨k, b⟩ => ⟨(k, b), rfl⟩)

def zor (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o radu",
    gazette := "Službeni glasnik Republike Srpske 1/16, 66/18, 91/21, 119/21, 112/23, 39/24, 28/26, 59/26",
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Pravilnik o vođenju evidencija o prisustvu radnika na radu",
    gazette := "Službeni glasnik Republike Srpske 40/16", article }

/-- A norm fixing (`.duty`) or allowing (`.permission`) `v` where `test` holds, with at most one
exception (`exc`: its source, and a test true where the exception holds). -/
def mk (src : Source) (k : Stance) (test : Worker → Bool) (v : Bool)
    (exc : Option (Source × (Worker → Bool)) := none)
    (yields : Source → Prop := fun _ => False) : MixedNorm Worker Bool where
  norm := { source := src, scope := fun s => test s = true, yields := yields,
            exceptions := match exc with
              | none => []
              | some (e, t) => [{ source := e, holds := fun s => t s = true }],
            deontic := k.deontic fun _ c => c = v }
  stance := k
  test := fun s => match exc with
    | none => test s
    | some (_, t) => test s && !t s
  value := fun _ => v
  test_iff := fun s => by
    cases exc with
    | none => exact ⟨fun h => ⟨h, fun _ he => nomatch he⟩, fun h => h.1⟩
    | some p =>
      obtain ⟨e, t⟩ := p
      simp only [Norm.applies, List.mem_singleton, forall_eq, Bool.and_eq_true, Bool.not_eq_true']
      cases t s <;> simp
  fixes := rfl

/-- The workers of Pravilnik čl. 6 st. 1: outside the employer's premises or domestic staff. -/
def chapter6 (s : Worker) : Bool := s.category != .other

/-- ZoR čl. 67 st. 4–5: the daily record states the start and end of each worker's daily work.
Yields, by čl. 1 st. 1, to other RS laws. -/
def law : MixedNorm Worker Bool :=
  mk (zor "čl. 67 st. 5") .duty (fun _ => true) true
    (yields := fun src => src.jurisdiction = .rs ∧ src.rank = .law ∧ src.act ≠ "Zakon o radu")

/-- Pravilnik čl. 3 st. 1 tač. 4 podtač. 1–2: the record obligatorily contains the start and end. -/
def startEnd : MixedNorm Worker Bool :=
  mk (pravilnik "čl. 3 st. 1") .duty (fun _ => true) true

/-- Pravilnik čl. 7 with čl. 6 st. 1: for the workers of čl. 6 the record contains at least the total
daily working time, so it may leave out the start and end; except where a special regulation,
collective agreement or employment contract provides otherwise. -/
def totalOnly : MixedNorm Worker Bool :=
  mk (pravilnik "čl. 7") .permission chapter6 false
    (some (pravilnik "čl. 6 st. 1", fun s => s.otherwise))

def norms : List (MixedNorm Worker Bool) := [law, startEnd, totalOnly]

/-- **The search answer over every situation.** -/
theorem search : MixedNorm.report norms allCases.all =
    [(⟨.outside, false⟩, "čl. 67 st. 5", "čl. 7"),
     (⟨.outside, false⟩, "čl. 3 st. 1", "čl. 7"),
     (⟨.outside, false⟩, "čl. 7", "čl. 67 st. 5"),
     (⟨.outside, false⟩, "čl. 7", "čl. 3 st. 1"),
     (⟨.domestic, false⟩, "čl. 67 st. 5", "čl. 7"),
     (⟨.domestic, false⟩, "čl. 3 st. 1", "čl. 7"),
     (⟨.domestic, false⟩, "čl. 7", "čl. 67 st. 5"),
     (⟨.domestic, false⟩, "čl. 7", "čl. 3 st. 1")] := by decide

/-- The witness: a remote worker, nothing providing otherwise. -/
def point : Worker := ⟨.outside, false⟩

theorem found : (point, law.toDRule, totalOnly.toDRule) ∈ MixedNorm.collisions norms allCases.all :=
  MixedNorm.mem_of_collide (List.Mem.head _) (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)))
    (allCases.complete _) ((MixedNorm.collide_iff _ _ _).2 ⟨rfl, rfl, by decide⟩)

/-- Law against bylaw: the law yields only to RS laws, the Pravilnik to nothing. -/
theorem unsettled : ¬ Settled law.norm totalOnly.norm ∧ ¬ Settled totalOnly.norm law.norm :=
  unsettled_of_rank_ne (by decide) (fun h => by obtain ⟨_, h, _⟩ := h; cases h) (fun h => nomatch h)

/-- **Genuine**: a worker outside the employer's premises; the law requires the record to state the
start and end of daily work, the Pravilnik is satisfied with the total daily time. -/
theorem genuine : GenuineConflictAt law.norm totalOnly.norm point :=
  (Candidate.ofMixedMem found).genuine unsettled.1 unsettled.2

theorem conflict : GenuineConflict law.norm totalOnly.norm := ⟨point, genuine⟩

theorem found_domestic :
    (⟨.domestic, false⟩, law.toDRule, totalOnly.toDRule) ∈ MixedNorm.collisions norms allCases.all :=
  MixedNorm.mem_of_collide (List.Mem.head _) (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)))
    (allCases.complete _) ((MixedNorm.collide_iff _ _ _).2 ⟨rfl, rfl, by decide⟩)

/-- The same for domestic staff. -/
theorem genuine_domestic : GenuineConflictAt law.norm totalOnly.norm ⟨.domestic, false⟩ :=
  (Candidate.ofMixedMem found_domestic).genuine unsettled.1 unsettled.2

/-- Within the Pravilnik, čl. 7 is *lex specialis* to čl. 3: one act and rank, čl. 7's conditions
strictly narrower (a worker of another category falls under čl. 3 only), no clause on priority. -/
theorem settled_withinPravilnik : Settled totalOnly.norm startEnd.norm :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => rfl, ⟨⟨.other, false⟩, rfl, show ¬ (chapter6 ⟨.other, false⟩ = true) by decide⟩⟩
    (fun _ h => nomatch h) (fun _ h => nomatch h) (fun _ h => nomatch h)

/-- So the search's čl. 3 / čl. 7 entries are no genuine conflict. -/
theorem not_genuine_withinPravilnik : ¬ GenuineConflict startEnd.norm totalOnly.norm :=
  not_genuineConflict_of_settled (.inr settled_withinPravilnik)

/-- Where a contract provides otherwise, Pravilnik čl. 6 st. 1 defeats čl. 7. -/
theorem exception_otherwise : ¬ GenuineConflictAt law.norm totalOnly.norm ⟨.outside, true⟩ :=
  not_genuine_of_defeated (.inr ⟨_, List.Mem.head _, rfl⟩)

/-- Repaired control: Pravilnik čl. 7 tač. 3 as "почетак и завршетак рада" in place of "укупно
дневно радно вријеме" (a duty to state them for the workers of čl. 6). -/
def totalRepaired : MixedNorm Worker Bool :=
  mk (pravilnik "čl. 7 (repaired)") .duty chapter6 true
    (some (pravilnik "čl. 6 st. 1", fun s => s.otherwise))

def repairedNorms : List (MixedNorm Worker Bool) := [law, startEnd, totalRepaired]

theorem repaired_search : (MixedNorm.collisions repairedNorms allCases.all).isEmpty := by decide

/-- The repaired list: no two of the norms collide in any situation. -/
theorem repaired : ∀ a ∈ repairedNorms, ∀ b ∈ repairedNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  (MixedNorm.noCollision_iff _ allCases).1 (List.isEmpty_iff.1 repaired_search)

end BihLaw.Benchmark.Bih0059
