import BihLaw.Defeasible

/-!
# BIH-1130, cross-check (MH-1231)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o srednjem strukovnom obrazovanju i obuci u Županiji
Zapadnohercegovačkoj (Narodne novine Županije Zapadnohercegovačke 2/25), read whole for scope, definitions and
transitional articles; Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni glasnik
BiH 63/08), read whole.

**Claim.** The conditions under which a pupil goes on to another occupation at the same qualification level are set by
the school's expert bodies (čl. 33 st. 3) and by the minister (čl. 41 st. 3; state čl. 7 st. 4).

## Readings

* *What čl. 33 st. 3 governs.* 'Nastavak obrazovanja za istu razinu kvalifikacije (horizontalna prohodnost)' is any
  continuation of vocational education towards a qualification of the same level, in the same school or another. A pupil
  who moves in the course of schooling continues education: čl. 41 st. 2 itself calls such a move 'nastaviti svoje
  školovanje … u drugom upisnom programu'. Read only of persons who already completed one qualification, st. 3 would
  not meet čl. 41 st. 3; its words set no such limit.
* *What čl. 41 st. 3 governs.* A move from one school to another ('iz škole u školu') where the occupation or the
  degree of education differs. The two conditions are alternatives ('ili').
* *'Uvjete utvrđuje …'* names the body that sets the conditions: every condition for the move is set by that body.
  A split (the minister some conditions, the school the others) honours neither, as neither provision reserves part of
  the conditions for the other. Čl. 41 st. 4 (nastavničko vijeće sets the content, manner and time limits of the
  differential exams) concerns the exams, not the conditions, and is compatible with both.
* No clause orders the two provisions. The clauses 'ako ovim Zakonom nije drukčije određeno' (čl. 2 st. 1) and čl. 54
  concern other laws.
-/

namespace BihLaw.Findings.Bih1130CrossCheck

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o srednjem strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 2/25", article }

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 63/08", article }

/-- A pupil who continues education in secondary vocational education and training. -/
structure Nastavak where
  /-- The education is vocational education in schools of the Županija (cantonal čl. 1, čl. 2 st. 3). -/
  uZupaniji : Bool
  /-- The pupil goes from one school to another ('iz škole u školu'). -/
  drugaSkola : Bool
  /-- The new school (programme) is for another occupation ('različitog zanimanja'). -/
  drugoZanimanje : Bool
  /-- The new school is of another degree of education ('stupnja obrazovanja' / 'nivoa obrazovanja'). -/
  drugiStupanj : Bool
  /-- The education continues for the same level of qualification ('za istu razinu kvalifikacije'). -/
  istaRazina : Bool

/-- Who sets a condition. -/
inductive Tijelo where
  | ministar
  | strucnaTijelaSkole
  | drugo
  deriving DecidableEq, Repr

/-- How the conditions for the continuation are set: for each condition, the body that sets it. -/
abbrev Uvjeti := List Tijelo

/-- The conditions exist and `t` sets them all. -/
def Utvrdjuje (t : Tijelo) (c : Uvjeti) : Prop := c ≠ [] ∧ ∀ u ∈ c, u = t

/-- Čl. 33 st. 3: "Uvjete i načine nastavka obrazovanja za istu razinu kvalifikacije (horizontalna prohodnost)
utvrđuju stručna tijela škole." Conditions: vocational education in the Županija (čl. 1, 2, čl. 33 st. 1 'u sustavu
strukovnog obrazovanja') and the same level of qualification. -/
def horizontalna : Norm Nastavak Uvjeti :=
  { source := zzh "čl. 33 st. 3", enacted := 20250131,
    scope := fun s => s.uZupaniji = true ∧ s.istaRazina = true,
    deontic := .duty fun _ c => Utvrdjuje .strucnaTijelaSkole c }

/-- Čl. 41 st. 3: "Uvjete za prijelaz iz škole u školu različitog zanimanja ili stupnja obrazovanja utvrđuje
ministar." Conditions: vocational education in the Županija, a move to another school, and another occupation or
another degree of education. -/
def prijelaz : Norm Nastavak Uvjeti :=
  { source := zzh "čl. 41 st. 3", enacted := 20250131,
    scope := fun s => s.uZupaniji = true ∧ s.drugaSkola = true ∧ (s.drugoZanimanje = true ∨ s.drugiStupanj = true),
    deontic := .duty fun _ c => Utvrdjuje .ministar c }

/-- State čl. 7 st. 4: "Uslove za prelazak iz škole u školu različitog zanimanja ili nivoa obrazovanja utvrđuje
odlukom nadležni ministar." In a canton the competent minister is the cantonal one (čl. 2 tač. d); čl. 24 binds the
cantons to align their laws. -/
def prelazakDrzavni : Norm Nastavak Uvjeti :=
  { source := okvirni "čl. 7 st. 4",
    scope := fun s => s.drugaSkola = true ∧ (s.drugoZanimanje = true ∨ s.drugiStupanj = true),
    deontic := .duty fun _ c => Utvrdjuje .ministar c }

/-- A pupil of a vocational school of the Županija moves to another school of the Županija for another occupation of
the same degree and the same level of qualification (e.g. one three-year trade to another). -/
def witness : Nastavak :=
  { uZupaniji := true, drugaSkola := true, drugoZanimanje := true, drugiStupanj := false, istaRazina := true }

/-- One set of conditions is not wholly the expert bodies' and wholly the minister's. -/
theorem not_both (c : Uvjeti) : ¬ (Utvrdjuje .strucnaTijelaSkole c ∧ Utvrdjuje .ministar c) := by
  intro ⟨⟨hne, h1⟩, ⟨_, h2⟩⟩
  cases c with
  | nil => exact hne rfl
  | cons u rest =>
    have e1 := h1 u (List.mem_cons_self _ _)
    have e2 := h2 u (List.mem_cons_self _ _)
    rw [e1] at e2
    cases e2

/-- The pupil of `witness` continues education for the same level of qualification (čl. 33 st. 3) and moves from one
school to a school of another occupation (čl. 41 st. 3): the expert bodies and the minister are each to set the
conditions. Neither provision is the special one: st. 3 of čl. 33 also covers a change within one school, st. 3 of
čl. 41 also a move to another level; both stand in one act. -/
theorem conflict : GenuineConflict horizontalna prijelaz := by
  refine ⟨witness, ⟨⟨by simp [horizontalna, witness], by simp [horizontalna]⟩,
    ⟨by simp [prijelaz, witness], by simp [prijelaz]⟩, not_both⟩, ?_⟩
  apply unsettled_within_act_of_incomparable (a := horizontalna) (b := prijelaz) rfl
  · exact not_moreSpecific_of (t := { witness with drugaSkola := false })
      (by simp [horizontalna, witness]) (by simp [prijelaz])
  · exact not_moreSpecific_of (t := { witness with drugiStupanj := true, istaRazina := false })
      (by simp [prijelaz, witness]) (by simp [horizontalna])
  all_goals intro src h; exact h

/-- The same pupil under the state framework law: it too gives the conditions to the minister, and no priority rule
of one legal order reaches the pair. -/
theorem conflict_state : GenuineConflict horizontalna prelazakDrzavni := by
  refine ⟨witness, ⟨⟨by simp [horizontalna, witness], by simp [horizontalna]⟩,
    ⟨by simp [prelazakDrzavni, witness], by simp [prelazakDrzavni]⟩, not_both⟩, ?_⟩
  exact unsettled_of_order_ne (by simp [horizontalna, prelazakDrzavni, zzh, okvirni]) (fun h => h) (fun h => h)

end BihLaw.Findings.Bih1130CrossCheck
