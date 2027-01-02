import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3157 (rejected): one breach by a public office-holder: fined exactly 1.000 KM (state Zakon o sprečavanju sukoba interesa čl. 35 st. 3) vs 5.000 to 15.000 KM (čl. 35 st. 5)

Formalized in MH-2178.

**The law**: Zakon o sprečavanju sukoba interesa u institucijama na nivou Bosne i Hercegovine, Službeni glasnik BiH 18/24, čl. 35:
* st. 3: 'Novčanu kaznu u iznosu od 1.000 KM Komisija izriče za povredu odredbi iz člana 8. stav (1), člana 9. stav (2), člana 15. st. (4), (5) i (7) i člana 16. st. (1), (4) i (5) ovog zakona.'
* st. 5: 'Novčanu kaznu u iznosu od 5.000 KM do 15.000 KM Komisija izriče nosiocu javne funkcije za povredu odredbi iz čl. 6, 7, 9, 10, 11, 12, 13, 14, 15. i 16. ovog zakona.'

**Why it is settled.** St. 3 names single paragraphs of čl. 9, 15 and 16; st. 5 names the articles whole. The provision breached is a different fact each time, so the items of the lists are compared one by one
(docs/method/conflicts--fines-and-penalties.md, 'Two fine ranges for one act'), and an article cited whole is a class. Every breach of a paragraph st. 3 names is a breach of its article, and each of the three articles has other duties
(čl. 9 st. 1, čl. 15 st. 6, čl. 16 st. 3). So st. 3 is the special rule and its 1.000 KM prevail (`settled`, `not_genuine`), also if st. 5 is not divided (`settled_against_whole_list`). Were st. 5 to prevail, naming paragraphs of these three articles in st. 3
would have no effect. St. 4 supports it: it raises the fine for whoever does not obey after 'sankcije iz stava (3)', so st. 3 is the first step of a scale.

**This is an inference**: neither paragraph has a clause such as 'osim'. Against it: voting in one's own interest (čl. 9 st. 2) then costs less than not telling the Commission (st. 1). That is odd, not contradictory.
The reading not taken compares st. 3 as a whole, with čl. 8 st. 1, which st. 5 does not name: the conditions cross and the conflict is genuine (`genuine_if_lists_compared_whole`).
-/

namespace BihLaw.Findings.Bih3157

/-- A breach by a public office-holder of one paragraph of the act. -/
structure Breach where
  article : Nat
  paragraph : Nat
  deriving Repr, DecidableEq

abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o sprečavanju sukoba interesa u institucijama na nivou Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 18/24", article }

/-- The paragraphs st. 3 names. -/
def Named3 (b : Breach) : Prop :=
  b ∈ [⟨8, 1⟩, ⟨9, 2⟩, ⟨15, 4⟩, ⟨15, 5⟩, ⟨15, 7⟩, ⟨16, 1⟩, ⟨16, 4⟩, ⟨16, 5⟩]

/-- The articles st. 5 names. -/
def Named5 (b : Breach) : Prop := b.article ∈ [6, 7, 9, 10, 11, 12, 13, 14, 15, 16]

instance (b : Breach) : Decidable (Named3 b) := inferInstanceAs (Decidable (b ∈ _))
instance (b : Breach) : Decidable (Named5 b) := inferInstanceAs (Decidable (b.article ∈ _))

/-- čl. 35 st. 3 (quoted above) for the paragraphs of one article. Compliant: exactly 1.000 KM. -/
def fixedFine (article : Nat) : Norm Breach FineKM :=
  { source := src "čl. 35 st. 3"
    enacted := 20240323
    scope := fun b => b.article = article ∧ Named3 b
    deontic := .duty fun _ c => c = 1000 }

/-- čl. 35 st. 5 (quoted above) for one article it names. Compliant: 5.000 to 15.000 KM. -/
def rangeFine (article : Nat) : Norm Breach FineKM :=
  { source := src "čl. 35 st. 5"
    enacted := 20240323
    scope := fun b => b.article = article ∧ Named5 b
    deontic := .duty fun _ c => 5000 ≤ c ∧ c ≤ 15000 }

/-- An office-holder votes on a contract of a relative's firm (čl. 9 st. 2). -/
def vote : Breach := ⟨9, 2⟩

theorem no_common_fine (c : FineKM) : ¬ (c = 1000 ∧ 5000 ≤ c ∧ c ≤ 15000) := by
  intro ⟨h, h5, _⟩
  rw [h] at h5
  exact absurd h5 (by decide)

/-- The two texts do collide. -/
theorem collide : Collide (fixedFine 9) (rangeFine 9) vote :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, (by decide : Named3 vote)⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, (by decide : Named5 vote)⟩, no_common_fine⟩

/-- The three articles both paragraphs reach. -/
def Shared (n : Nat) : Prop := n = 9 ∨ n = 15 ∨ n = 16

theorem named5_of_shared {b : Breach} (h : Shared b.article) : Named5 b := by
  unfold Named5
  rcases h with h | h | h <;> rw [h] <;> decide

/-- Each shared article has a duty st. 3 does not name: čl. 9 st. 1 (telling the Commission), čl. 15 st. 6 (no money), čl. 16 st. 3 (accurate data). -/
theorem more_specific (n : Nat) (h : Shared n) : MoreSpecific (fixedFine n) (rangeFine n) := by
  refine ⟨fun b hb => ⟨hb.1, named5_of_shared (by rw [hb.1]; exact h)⟩, ?_⟩
  rcases h with rfl | rfl | rfl
  · exact ⟨⟨9, 1⟩, ⟨rfl, (by decide : Named5 ⟨9, 1⟩)⟩, fun hb => absurd hb.2 (by decide : ¬ Named3 ⟨9, 1⟩)⟩
  · exact ⟨⟨15, 6⟩, ⟨rfl, (by decide : Named5 ⟨15, 6⟩)⟩, fun hb => absurd hb.2 (by decide : ¬ Named3 ⟨15, 6⟩)⟩
  · exact ⟨⟨16, 3⟩, ⟨rfl, (by decide : Named5 ⟨16, 3⟩)⟩, fun hb => absurd hb.2 (by decide : ¬ Named3 ⟨16, 3⟩)⟩

/-- *Lex specialis* within the act, for each of the three articles. -/
theorem settled (n : Nat) (h : Shared n) : Settled (fixedFine n) (rangeFine n) :=
  settled_specialis_within_act rfl rfl rfl (more_specific n h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection. -/
theorem not_genuine : ∀ n, Shared n → ¬ GenuineConflict (fixedFine n) (rangeFine n) :=
  fun n hn ⟨_, h⟩ => not_genuine_of_settled (Or.inl (settled n hn)) h

/-! ## Other comparisons -/

/-- st. 5 undivided. -/
def rangeWhole : Norm Breach FineKM := { rangeFine 0 with scope := Named5 }

theorem settled_against_whole_list (n : Nat) (h : Shared n) : Settled (fixedFine n) rangeWhole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun b hb => named5_of_shared (by rw [hb.1]; exact h), ⟨10, 2⟩, (by decide : Named5 ⟨10, 2⟩), fun hb => absurd hb.2 (by decide : ¬ Named3 ⟨10, 2⟩)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- st. 3 undivided. -/
def fixedWhole : Norm Breach FineKM := { fixedFine 0 with scope := Named3 }

/-- The reading not taken: both lists whole. čl. 8 st. 1 is under st. 3 only, čl. 10 st. 2 under st. 5 only. -/
theorem genuine_if_lists_compared_whole : GenuineConflict fixedWhole rangeWhole :=
  ⟨vote,
    ⟨Norm.applies_of_no_exceptions rfl (by decide : Named3 vote), Norm.applies_of_no_exceptions rfl (by decide : Named5 vote), no_common_fine⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨8, 1⟩) (by decide : Named3 ⟨8, 1⟩) (by decide : ¬ Named5 ⟨8, 1⟩))
      (not_moreSpecific_of (t := ⟨10, 2⟩) (by decide : Named5 ⟨10, 2⟩) (by decide : ¬ Named3 ⟨10, 2⟩))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3157
