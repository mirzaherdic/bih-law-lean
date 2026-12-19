import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0272: bookkeeper's share of a post for a secondary school of exactly 300 pupils: 0,33 for a school 'do 300 učenika' vs 0,66 for one 'od 300 do 600 učenika' (USK Pedagoški standardi i normativi za srednje obrazovanje čl. 30 st. 3, as replaced by 28/24)

Pedagoški standardi i normativi za srednje obrazovanje (Službeni glasnik Unsko-sanskog kantona 2/23, 23/23, 28/24;
the amending acts applied by hand in `corpus/`, no official consolidated text). Čl. 30 is the text of 28/24 čl. 4,
which replaced the whole article ('stupaju na snagu danom donošenja', 2. 9. 2024). The standards were adopted under
the Zakon o srednjem obrazovanju 17/12; the Zakon o srednjem obrazovanju 29/25, which repealed that law, keeps them in
application until new standards are adopted (čl. 197 st. 2). Formalized in MH-156.

Čl. 30 st. 1 lists the administrative and financial staff of a secondary school, a school centre and a pupils'
home ('Sekretar-blagajnik 1 / Knjigovođa 0,33-1'); st. 2: 'Ovisno o veličini škole, odnosno o broju učenika, broj
izvršilaca knjigovođa se utvrđuje u rasponu od 0,33 do 1 izvršioca.'; st. 3: 'Škola koja ima do 300 učenika
priznaje joj se 0,33 izvršioca. Škola koja ima od 300 do 600 učenika, priznaje joj se 0,66 izvršioca. Škola koja ima
više od 600 učenika, priznaje joj se 1 izvršilac.'

Modelling choices.
* Situation: a secondary school by its number of pupils (a whole count). St. 3 has no other condition and the
  standards write no exception to it.
* Conduct: the bookkeeper's share of a post recognised under st. 3, in hundredths of a post (33, 66, 100). St. 2
  says the number 'se utvrđuje … ovisno o … broju učenika': st. 3 determines one number for each pupil count, so each
  sentence is a duty on the body that fixes the recognised posts to recognise exactly its share. St. 4 (0,03 for
  each class above the optimum) adds a separate share to this base and is not modelled.
* Endpoints: 'do 300 učenika' includes 300, 'od 300 do 600 učenika' includes 300 and 600 (the ordinary meaning of
  'do' and 'od'); 'više od 600' is strictly above 600. That reading is the doubt of the finding.
* Priority: one paragraph of one act, so *lex posterior* does not order the sentences (28/24 replaced the article
  as a whole, so the three sentences are of one date); no clause says which prevails; neither band contains the
  other (200 pupils are in the first only, 400 in the second only).
-/

namespace BihLaw.Findings.Bih0272

/-- A secondary school whose bookkeeper posts are recognised under čl. 30 st. 3. -/
structure School where
  /-- The school's number of pupils ('škola koja ima … učenika'). -/
  pupils : Nat
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pedagoški standardi i normativi za srednje obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 2/23, 23/23, 28/24", article }

/-- Čl. 30 st. 3, first sentence: "Škola koja ima do 300 učenika priznaje joj se 0,33 izvršioca."

Conditions encoded: at most 300 pupils ('do 300', inclusive). Compliant: 0,33 of a post (33 hundredths). -/
def upTo300 : Norm School Nat :=
  { source := src "čl. 30 st. 3"
    scope := fun s => s.pupils ≤ 300
    deontic := .duty fun _ h => h = 33 }

/-- Čl. 30 st. 3, second sentence: "Škola koja ima od 300 do 600 učenika, priznaje joj se 0,66 izvršioca."

Conditions encoded: from 300 to 600 pupils, both included ('od … do'). Compliant: 0,66 of a post. -/
def from300to600 : Norm School Nat :=
  { source := src "čl. 30 st. 3"
    scope := fun s => 300 ≤ s.pupils ∧ s.pupils ≤ 600
    deontic := .duty fun _ h => h = 66 }

/-- Čl. 30 st. 3, third sentence: "Škola koja ima više od 600 učenika, priznaje joj se 1 izvršilac." Conditions
encoded: more than 600 pupils. Compliant: one post. Used only in the controls. -/
def over600 : Norm School Nat :=
  { source := src "čl. 30 st. 3"
    scope := fun s => 600 < s.pupils
    deontic := .duty fun _ h => h = 100 }

/-- Witness: a secondary school with exactly 300 pupils. -/
def witness : School := { pupils := 300 }

theorem collide : Collide upTo300 from300to600 witness :=
  ⟨Norm.applies_of_no_exceptions rfl (show 300 ≤ 300 by decide),
    Norm.applies_of_no_exceptions rfl (show 300 ≤ 300 ∧ 300 ≤ 600 by decide),
    fun h ⟨(h1 : h = 33), (h2 : h = 66)⟩ => absurd (h1.symm.trans h2) (by decide)⟩

/-- 200 pupils are in the first band only, 400 in the second only: neither is narrower. -/
theorem incomparable : ¬ MoreSpecific upTo300 from300to600 ∧ ¬ MoreSpecific from300to600 upTo300 :=
  ⟨not_moreSpecific_of (t := { pupils := 200 }) (show 200 ≤ 300 by decide)
      (show ¬ (300 ≤ 200 ∧ 200 ≤ 600) by decide),
    not_moreSpecific_of (t := { pupils := 400 }) (show 300 ≤ 400 ∧ 400 ≤ 600 by decide)
      (show ¬ 400 ≤ 300 by decide)⟩

/-- The witness in words: a secondary school in the canton has exactly 300 pupils. It 'ima do 300 učenika', so the
first sentence of čl. 30 st. 3 recognises it 0,33 of a bookkeeper's post; it 'ima od 300 do 600 učenika', so the
second recognises 0,66. The recognised number of posts is one number, and no share is both. One paragraph, neither
band narrower, no clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict upTo300 from300to600 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The overlap is that one count. -/
theorem overlap_only_at_300 (s : School) (ha : upTo300.scope s) (hb : from300to600.scope s) :
    s.pupils = 300 := by
  simp only [upTo300, from300to600] at ha hb
  omega

/-- Control: at 600 only the second band governs ('više od 600' excludes it). -/
theorem second_third_apart (s : School) : ¬ (from300to600.scope s ∧ over600.scope s) := by
  simp only [from300to600, over600]
  omega

end BihLaw.Findings.Bih0272
