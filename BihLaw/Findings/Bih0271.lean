import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0271: bookkeeper's share of a post for a primary school of exactly 300 pupils: 0,33 for a school 'do 300 učenika' vs 0,66 for one 'od 300 do 600 učenika' (USK Pedagoški standardi i normativi za osnovno obrazovanje čl. 41 st. 3)

Pedagoški standardi i normativi za osnovno obrazovanje (Službeni glasnik Unsko-sanskog kantona 20/24, the
original text; a bylaw of the cantonal Government; in force on adoption, 19. 6. 2024, čl. 83; no amending act
found). Formalized in MH-156.

Čl. 41 st. 1 lists the administrative and financial staff of a primary school ('Sekretar-blagajnik 1 Knjigovođa
0,33-1'); st. 2: 'Ovisno o veličini škole, odnosno o broju učenika, broj izvršilaca knjigovođa se utvrđuje u
rasponu od 0,33 do 1 izvršioca.'; st. 3: 'Škola koja ima do 300 učenika, priznaje joj se 0,33 izvršioca. Škola
koja ima od 300 do 600 učenika, priznaje joj se 0,66 izvršioca. Škola koja ima više od 600 učenika, priznaje joj se
1 izvršilac.' The director decides 'o priznatom broju izvršilaca za školsku godinu' (čl. 40 st. 2).

Modelling choices.
* Situation: a primary school by its number of pupils (a whole count). St. 3 has no other condition and the bylaw
  writes no exception to it.
* Conduct: the bookkeeper's share of a post recognised to the school under st. 3, in hundredths of a post (33, 66,
  100). St. 2 says the number 'se utvrđuje … ovisno o … broju učenika': st. 3 determines one number for each pupil
  count, so each sentence is a duty on the body that fixes the recognised posts to recognise exactly its share (read
  as an entitlement, 'priznaje joj se 0,33' is still exactly 0,33, not 'at least'). The additions of čl. 42 st. 2–5
  (0,03 for each class above the optimum, 0,10 for an inclusion centre, extended stay or adult education) are
  separate shares added to this base and are not modelled; they change no band of st. 3.
* Endpoints: 'do 300 učenika' includes 300, 'od 300 do 600 učenika' includes 300 and 600 (the ordinary meaning of
  'do' and 'od'); 'više od 600' is strictly above 600. The same bylaw says 'manje od 250' where it means below
  (čl. 11 st. 5), so 'do 300' is not read as 'manje od 300'. That reading is the doubt of the finding.
* Priority: one paragraph of one act, so *lex posterior* does not order the sentences; no clause says which
  prevails; neither band contains the other (200 pupils are in the first only, 400 in the second only).
-/

namespace BihLaw.Findings.Bih0271

/-- A primary school whose bookkeeper posts are recognised under čl. 41 st. 3. -/
structure School where
  /-- The school's number of pupils ('škola koja ima … učenika'). -/
  pupils : Nat
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pedagoški standardi i normativi za osnovno obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 20/24", article }

/-- Čl. 41 st. 3, first sentence: "Škola koja ima do 300 učenika, priznaje joj se 0,33 izvršioca."

Conditions encoded: at most 300 pupils ('do 300', inclusive). Compliant: 0,33 of a post (33 hundredths). -/
def upTo300 : Norm School Nat :=
  { source := src "čl. 41 st. 3"
    scope := fun s => s.pupils ≤ 300
    deontic := .duty fun _ h => h = 33 }

/-- Čl. 41 st. 3, second sentence: "Škola koja ima od 300 do 600 učenika, priznaje joj se 0,66 izvršioca."

Conditions encoded: from 300 to 600 pupils, both included ('od … do'). Compliant: 0,66 of a post. -/
def from300to600 : Norm School Nat :=
  { source := src "čl. 41 st. 3"
    scope := fun s => 300 ≤ s.pupils ∧ s.pupils ≤ 600
    deontic := .duty fun _ h => h = 66 }

/-- Čl. 41 st. 3, third sentence: "Škola koja ima više od 600 učenika, priznaje joj se 1 izvršilac." Conditions
encoded: more than 600 pupils. Compliant: one post. Used only in the controls. -/
def over600 : Norm School Nat :=
  { source := src "čl. 41 st. 3"
    scope := fun s => 600 < s.pupils
    deontic := .duty fun _ h => h = 100 }

/-- Witness: a primary school with exactly 300 pupils. -/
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

/-- The witness in words: a primary school in the canton has exactly 300 pupils. It 'ima do 300 učenika', so the
first sentence of čl. 41 st. 3 recognises it 0,33 of a bookkeeper's post; it 'ima od 300 do 600 učenika', so the
second recognises 0,66. The director's decision on the recognised posts (čl. 40 st. 2) can state one share, and no
share is both. One paragraph, neither band narrower, no clause on priority: the collision is genuine. -/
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

end BihLaw.Findings.Bih0271
