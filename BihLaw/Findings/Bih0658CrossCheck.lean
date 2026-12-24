import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0658, cross-check (MH-1103)

Second formalization, written without reading `BihLaw.Findings.Bih0658` or the finding's explanation
(`docs/method/cross-check.md`). From the claim and the texts in
`corpus/state/okvirni-zakon-o-osnovnom-i-srednjem-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH 18/03)
and `corpus/canton-tuzlanski/zakon-o-osnovnom-odgoju-i-obrazovanju/` (consolidated text 10/20 with the later
amendments applied to it, up to 5/25).

**State law.** čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila
navršava šest godina života …". A child who turns six after 1 April is not yet six by 1 April of that year; the
first calendar year in which the child is, is the next one. čl. 16 st. 4: the authorities, "na inicijativu ili uz
saglasnost roditelja", "mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja, ukoliko je to
u najboljem interesu djeteta". čl. 1 st. 16 binds the cantonal authorities and the schools to the law's "principe i
norme".

**Cantonal law.** čl. 6 st. 2: "Обавезно образовање почиње у календарској години у којој дијете до 1. септембра
навршава шест година живота …" (čl. 5 st. 1 defines the pupil bound to attend by the same date). čl. 6 st. 3: the
Ministry may on the parents' request allow an earlier start, for a child turning six by 31 December, or a year's
deferral. čl. 27 st. 1 makes the parent enrol the child for the period of compulsory education, čl. 135 fines the
parent who does not (200 to 1 000 KM): the start čl. 6 st. 2 fixes is binding on the parent.

**The collision.** A child who turns six from 2 April to 1 September, with no individual permission. The state law
starts compulsory education the year after, the canton the same year.

**Readings.**

* The conduct is the calendar year in which compulsory education begins for the child; both articles fix it.
* "do 1. aprila", "do 1. septembra" include the day named. Read exclusive, only children born on those two days move.
* An individual permission is an exception of both norms. It needs the parents' initiative or consent (state) or
  request (canton). A general cantonal rule is not such a permission: it asks no parent.
* čl. 1 st. 17 of the state law forbids lowering its principles and standards. It does not say that an authority may
  start the obligation earlier: čl. 16 st. 4 itself makes an earlier start depend on the parents.

**Priority.** Two legal orders and no clause giving way in either article, so no reconciling rule applies.
-/

namespace BihLaw.Findings.Bih0658CrossCheck

open BihLaw

/-- A child and the decisions taken on the start of the child's compulsory education. -/
structure Child where
  /-- lives in Tuzlanski kanton, whose law applies there -/
  inCanton : Bool
  /-- the calendar year of the sixth birthday -/
  sixthYear : Nat
  /-- the sixth birthday as month * 100 + day (1 June = 601) -/
  sixthDay : Nat
  /-- the parents initiated, requested or consented to another start -/
  parentsAgree : Bool
  /-- the competent authority allowed this child a start one year earlier, in the child's best interest -/
  earlierAllowed : Bool
  /-- the competent authority allowed this child a start one year later, in the child's best interest -/
  laterAllowed : Bool
  deriving Repr, DecidableEq

/-- The first calendar year in which the child is six by the day `cutoff`. -/
def yearSixBy (cutoff : Nat) (s : Child) : Nat :=
  if s.sixthDay ≤ cutoff then s.sixthYear else s.sixthYear + 1

/-- An individual decision for another start, with the parents. -/
def individualStart (s : Child) : Prop :=
  s.parentsAgree = true ∧ (s.earlierAllowed = true ∨ s.laterAllowed = true)

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article }

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о основном одгоју и образовању",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 8/21, 11/21, 22/21, 5/22, 6/22 – presuda Ustavnog suda FBiH U-31/21, 10/22, 11/22, 9/23 – presuda Ustavnog suda FBiH U-25/22, 12/23, 5/25",
    article }

/-- čl. 16 st. 2: compulsory education begins in the calendar year in which the child turns six by 1 April. Every
child (čl. 16 st. 1), everywhere in BiH (čl. 1 st. 16). Exception: st. 4, an earlier or later start allowed on the
parents' initiative or with their consent. -/
def stateStart : Norm Child Nat :=
  { source := stateSrc "čl. 16 st. 2",
    scope := fun _ => True,
    exceptions := [{ source := stateSrc "čl. 16 st. 4", holds := individualStart }],
    deontic := .duty fun s year => year = yearSixBy 401 s }

/-- čl. 6 st. 2 (with čl. 27 st. 1 and čl. 135, which bind the parent to it): compulsory education begins in the
calendar year in which the child turns six by 1 September. Condition: a child in the canton. Exception: st. 3, an
earlier or deferred start allowed on the parents' request. -/
def cantonStart : Norm Child Nat :=
  { source := cantonSrc "čl. 6 st. 2",
    scope := fun s => s.inCanton = true,
    exceptions := [{ source := cantonSrc "čl. 6 st. 3", holds := individualStart }],
    deontic := .duty fun s year => year = yearSixBy 901 s }

/-- Every child in the canton turning six after 1 April and by 1 September, without an individual decision, falls
under both norms, and they start compulsory education in different years. -/
theorem collide_of (s : Child) (hc : s.inCanton = true) (h1 : 401 < s.sixthDay) (h2 : s.sixthDay ≤ 901)
    (hn : ¬ individualStart s) : Collide stateStart cantonStart s := by
  refine ⟨⟨trivial, ?_⟩, ⟨hc, ?_⟩, ?_⟩
  · intro e he
    cases List.mem_singleton.1 he
    exact hn
  · intro e he
    cases List.mem_singleton.1 he
    exact hn
  · intro year h
    have ha : year = yearSixBy 401 s := h.1
    have hb : year = yearSixBy 901 s := h.2
    simp only [yearSixBy] at ha hb
    split at ha <;> split at hb <;> omega

theorem unsettled : ¬ Settled stateStart cantonStart ∧ ¬ Settled cantonStart stateStart :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- A child in Tuzla who turns six on 1 June 2026; the parents asked for nothing and consented to nothing. -/
def witness : Child :=
  { inCanton := true, sixthYear := 2026, sixthDay := 601, parentsAgree := false,
    earlierAllowed := false, laterAllowed := false }

/-- The child of `witness`: by čl. 16 st. 2 of the state law compulsory education begins in 2027, by čl. 6 st. 2 of
the cantonal law in 2026, when the parents must enrol the child or be fined. -/
theorem conflict : GenuineConflict stateStart cantonStart :=
  ⟨witness, collide_of witness rfl (by decide) (by decide) (fun h => by cases h.1), unsettled⟩

/-- Control: for a child who turns six by 1 April, both laws start in the same year. -/
theorem same_start_by_1_april (s : Child) (h : s.sixthDay ≤ 401) : yearSixBy 401 s = yearSixBy 901 s := by
  simp only [yearSixBy]
  split <;> split <;> omega

end BihLaw.Findings.Bih0658CrossCheck
