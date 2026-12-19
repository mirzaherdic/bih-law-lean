import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0270: primary school director's pay supplement for a school of exactly 400 pupils: 10 % for a school 'do 400 učenika' vs 15 % for one 'od 400 do 600 učenika' (USK Pedagoški standardi i normativi za osnovno obrazovanje čl. 40 st. 5 tač. a–b)

Pedagoški standardi i normativi za osnovno obrazovanje (Službeni glasnik Unsko-sanskog kantona 20/24, the
original text; a bylaw of the cantonal Government adopted under čl. 38 st. 2 of the Zakon o osnovnom odgoju i
obrazovanju; in force on adoption, 19. 6. 2024, čl. 83; no amending act found). Formalized in MH-156.

Čl. 40 st. 5: 'Direktoru se priznaje dodatak na platu kako slijedi: a) škola koja ima do 400 učenika, priznaje se
dodatak na platu direktoru škole od 10%, b) škola koja ima od 400 do 600 učenika, priznaje se dodatak na platu
direktoru škole od 15%, c) škola koja ima preko 600 učenika, priznaje se dodatak na platu direktoru škole od 20%.'

Modelling choices.
* Situation: a primary school by its number of pupils (a whole count). The paragraph has no other condition and
  no article of the bylaw makes an exception to it (the bylaw's scope, čl. 1: 'pedagoški i materijalni uvjeti za
  rad osnovnih škola na području Unsko-sanskog kantona').
* Conduct: the supplement, in per cent of the director's pay, that is recognised ('priznaje se dodatak … od 10%').
  Each point fixes one rate: a rate other than the one the point names is not what the bylaw recognises, so each
  point is a duty on the body computing the pay to recognise exactly its rate. The three points answer one question
  for one director, so two different rates for one school clash.
* Endpoints: 'do 400 učenika' includes 400 and 'od 400 do 600 učenika' includes both 400 and 600 (the ordinary
  meaning of 'do' and 'od'); 'preko 600' is strictly above 600. The same bylaw writes 'manje od 250' where it means
  below (čl. 11 st. 5) and 'više od 600' where it means above (čl. 41 st. 3), so 'do 400' is not read as 'manje od
  400'. That reading is the doubt of the finding: read 'do 400' as below 400, the overlap disappears.
* Priority: one act and one paragraph, so *lex posterior* does not order the points; no clause of the bylaw says
  which prevails; neither band contains the other (300 pupils are in tač. a only, 500 in tač. b only).
-/

namespace BihLaw.Findings.Bih0270

/-- A primary school whose director is recognised a pay supplement under čl. 40 st. 5. -/
structure School where
  /-- The school's number of pupils ('škola koja ima … učenika'). -/
  pupils : Nat
  deriving Repr

/-- Conduct: the pay supplement recognised to the director, in per cent. -/
abbrev Percent := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pedagoški standardi i normativi za osnovno obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 20/24", article }

/-- Čl. 40 st. 5 tač. a: "Direktoru se priznaje dodatak na platu kako slijedi: a) škola koja ima do 400 učenika,
priznaje se dodatak na platu direktoru škole od 10%,"

Conditions encoded: at most 400 pupils ('do 400', inclusive). Compliant: a supplement of 10 %. -/
def bandA : Norm School Percent :=
  { source := src "čl. 40 st. 5 tač. a"
    scope := fun s => s.pupils ≤ 400
    deontic := .duty fun _ p => p = 10 }

/-- Čl. 40 st. 5 tač. b: "b) škola koja ima od 400 do 600 učenika, priznaje se dodatak na platu direktoru škole od
15%,"

Conditions encoded: from 400 to 600 pupils, both included ('od … do'). Compliant: a supplement of 15 %. -/
def bandB : Norm School Percent :=
  { source := src "čl. 40 st. 5 tač. b"
    scope := fun s => 400 ≤ s.pupils ∧ s.pupils ≤ 600
    deontic := .duty fun _ p => p = 15 }

/-- Čl. 40 st. 5 tač. c: "c) škola koja ima preko 600 učenika, priznaje se dodatak na platu direktoru škole od
20%." Conditions encoded: more than 600 pupils. Compliant: 20 %. Used only in the controls. -/
def bandC : Norm School Percent :=
  { source := src "čl. 40 st. 5 tač. c"
    scope := fun s => 600 < s.pupils
    deontic := .duty fun _ p => p = 20 }

/-- Witness: a primary school with exactly 400 pupils. -/
def witness : School := { pupils := 400 }

theorem collide : Collide bandA bandB witness :=
  ⟨Norm.applies_of_no_exceptions rfl (show 400 ≤ 400 by decide),
    Norm.applies_of_no_exceptions rfl (show 400 ≤ 400 ∧ 400 ≤ 600 by decide),
    fun p ⟨(h1 : p = 10), (h2 : p = 15)⟩ => absurd (h1.symm.trans h2) (by decide)⟩

/-- 300 pupils are in tač. a only, 500 in tač. b only: neither band is narrower. -/
theorem incomparable : ¬ MoreSpecific bandA bandB ∧ ¬ MoreSpecific bandB bandA :=
  ⟨not_moreSpecific_of (t := { pupils := 300 }) (show 300 ≤ 400 by decide)
      (show ¬ (400 ≤ 300 ∧ 300 ≤ 600) by decide),
    not_moreSpecific_of (t := { pupils := 500 }) (show 400 ≤ 500 ∧ 500 ≤ 600 by decide)
      (show ¬ 500 ≤ 400 by decide)⟩

/-- The witness in words: a primary school in the canton has exactly 400 pupils. It 'ima do 400 učenika', so tač. a
recognises its director a supplement of 10 %; it 'ima od 400 do 600 učenika', so tač. b recognises 15 %. One pay
carries one supplement, and no rate is both 10 % and 15 %. One paragraph, neither band narrower than the other, no
clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict bandA bandB :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The overlap is that one count: below 400 only tač. a governs, above it only tač. b. -/
theorem overlap_only_at_400 (s : School) (ha : bandA.scope s) (hb : bandB.scope s) : s.pupils = 400 := by
  simp only [bandA, bandB] at ha hb
  omega

/-- Control: the other boundary does not collide; tač. c ('preko 600') never meets tač. b. -/
theorem b_c_apart (s : School) : ¬ (bandB.scope s ∧ bandC.scope s) := by
  simp only [bandB, bandC]
  omega

end BihLaw.Findings.Bih0270
