import BihLaw.Defeasible

/-!
# BIH-1882: a sound index finger with a poor print: the index finger is taken (state Zakon o putnim ispravama čl. 19c st. 2) vs another finger of the hand (Agency instruction 83/13 čl. 5 st. 3)

Formalized in MH-1383. Law ("ZPI"): Službeni glasnik BiH 4/97 to 60/13; čl. 19c was written by 60/13 čl. 9, in force 7. 8. 2013.

* ZPI čl. 19c st. 1: the applicant for an electronic travel document gives 'lične biometrijske podatke (slika, otisak dva prsta i potpis)'.
* ZPI čl. 19c st. 2: 'Od lica iz stava 1. ovog člana uzimaju se otisci lijevog i desnog kažiprsta, ako podnosilac zahtjeva nema kažiprst ili je vrh kažiprsta
  povrijeđen, uzima se otisak srednjeg ili nekog drugog prsta, a ako nema jedne ruke, uzima se otisak kažiprsta i srednjeg ili nekog drugog prsta druge ruke.
  Otisci prstiju ne uzimaju se ako to zbog medicinskih razloga, koji nisu privremeni, nije moguće.' St. 4: none from a child under twelve.
* Instruction čl. 5 st. 3: 'Za svaku ruku, ukoliko je kažiprst povrijeđen ili nedostaje, ili ima ISO/IEC 1979-4 rezultat od 0 do 25, uzima se otisak srednjeg
  prsta, prstenjaka ili palca iste ruke te će se uzeti u obzir i bit će snimljen najviši ISO rezultat koji je moguć. Ako svi prsti jedne ruke daju otisak lošeg
  kvaliteta shodno naprijed navedenom standardu, uzet će se otisak prsta sa najboljim rezultatom.' The last sentence can lead back to the index finger
  (`no_collision_if_index_best`; added in MH-1713 after the cross-check).

**One finger of each hand.** The law takes two prints in all. A person with both hands gives one of each hand, so a second finger of one hand has no place
beside the index finger. If the law did not count, both could be taken (`no_collision_if_more_allowed`).

**The third case.** The law names two cases for another finger, no index finger and an injured tip. A low score is neither, if the skin is only dry or finely
ridged. A worn tip held to be injured is no witness (`no_collision_if_injured`).

**Čl. 19c st. 5** ('U skladu sa Zakonom o Agenciji, Agencija propisuje detaljnije načine uzimanja biometrijskih podataka') lets the Agency say how the data are
taken. Which finger is taken is fixed by st. 2 itself, and st. 5 has no words that let the Agency depart from it. No `yields`.

**Priority.** A bylaw against its law: *lex superior* names the law and does not settle.
-/

namespace BihLaw.Findings.Bih1882

open BihLaw

/-- An applicant for an electronic travel document who has both hands, and one of the hands. -/
structure Hand where
  /-- age in completed years -/
  age : Nat
  /-- the hand has no index finger -/
  indexMissing : Bool
  /-- 'vrh kažiprsta povrijeđen' -/
  tipInjured : Bool
  /-- no prints can be taken for medical reasons that are not temporary -/
  medicalBar : Bool
  /-- the quality score of the index finger's print -/
  score : Nat
  /-- every finger of the hand gives a poor print, and the index finger's is the best of them -/
  indexBestOfPoor : Bool
  /-- fingerprints cannot be taken for the moment (ZPI čl. 29 st. 4) -/
  temporaryBar : Bool
  /-- the data of an application of the last 36 months are used (instruction čl. 2 st. 2) -/
  storedDataUsed : Bool
  deriving Repr

/-- The prints of this hand that are taken for the document. -/
structure Prints where
  index : Bool
  /-- another finger: the middle finger, ring finger or thumb, or where all are poor the best one -/
  other : Bool
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13", article }

def instructionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Uputstvo o načinu uzimanja biometrijskih podataka u postupku izdavanja putnih isprava",
    gazette := "Službeni glasnik BiH 83/13", article }

/-- ZPI čl. 19c st. 2, first limb, with st. 1 (quoted above): the index finger is there and its tip uninjured. Exceptions: st. 2, last sentence, st. 4
and čl. 29 st. 4.
Compliant: the index finger's print and no second one of this hand. -/
def indexFinger : Norm Hand Prints :=
  { source := lawSource "čl. 19c st. 2"
    enacted := 20130807
    scope := fun h => h.indexMissing = false ∧ h.tipInjured = false
    exceptions :=
      [{ source := lawSource "čl. 19c st. 2", holds := fun h => h.medicalBar = true },
       { source := lawSource "čl. 19c st. 4", holds := fun h => h.age < 12 },
       { source := lawSource "čl. 29 st. 4", holds := fun h => h.temporaryBar = true }]
    deontic := .duty fun _ p => p.index = true ∧ p.other = false }

/-- Instruction čl. 5 st. 3 (quoted above): the index finger is missing, injured or scores 0 to 25. Exceptions: čl. 5 st. 4 (medical reasons, as in the law),
čl. 7 st. 1 (a child under twelve), čl. 5 st. 3, last sentence (the index finger is the best of a poor hand), čl. 2 st. 2 (stored data) and ZPI čl. 29 st. 4. Compliant: another finger of the same hand is taken. -/
def otherFinger : Norm Hand Prints :=
  { source := instructionSource "čl. 5 st. 3"
    enacted := 20131105
    scope := fun h => h.indexMissing = true ∨ h.tipInjured = true ∨ h.score ≤ 25
    exceptions :=
      [{ source := instructionSource "čl. 5 st. 4", holds := fun h => h.medicalBar = true },
       { source := instructionSource "čl. 7 st. 1", holds := fun h => h.age < 12 },
       { source := instructionSource "čl. 5 st. 3", holds := fun h => h.indexBestOfPoor = true },
       { source := instructionSource "čl. 2 st. 2", holds := fun h => h.storedDataUsed = true },
       { source := lawSource "čl. 29 st. 4", holds := fun h => h.temporaryBar = true }]
    deontic := .duty fun _ p => p.other = true }

/-- A woman of 40 with dry skin: both index fingers sound, the right one scores 20 and the middle finger beside it better. First application in years. -/
def witness : Hand :=
  { age := 40, indexMissing := false, tipInjured := false, medicalBar := false, score := 20, indexBestOfPoor := false, temporaryBar := false
    storedDataUsed := false }

theorem collide : Collide indexFinger otherFinger witness := by
  refine ⟨⟨⟨rfl, rfl⟩, ?_⟩, ⟨Or.inr (Or.inr (by decide)), ?_⟩, fun p h => Bool.noConfusion (h.1.2.symm.trans h.2)⟩ <;>
  · intro e he
    simp only [indexFinger, otherFinger, List.mem_cons, List.not_mem_nil, or_false] at he
    first
      | (rcases he with rfl | rfl | rfl | rfl | rfl <;> simp [witness])
      | (rcases he with rfl | rfl | rfl <;> simp [witness])

/-- The witness in words: a woman of 40 applies for a passport. Her right index finger is sound, but its print scores 20. Under the law its print is taken, and one
of the left hand, two in all. Under the instruction the middle finger, ring finger or thumb of the right hand is taken. -/
theorem conflict : GenuineConflict indexFinger otherFinger :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- With an injured tip the law itself turns to another finger. -/
theorem no_collision_if_injured (h : Hand) (hi : h.tipInjured = true) : ¬ Collide indexFinger otherFinger h :=
  fun hc => Bool.noConfusion (hi.symm.trans hc.1.1.2)

/-- Where the whole hand is poor and the index finger is the best of it, the instruction takes the index finger too. -/
theorem no_collision_if_index_best (h : Hand) (hi : h.indexBestOfPoor = true) : ¬ Collide indexFinger otherFinger h :=
  not_collide_of_defeated_right ⟨_, .tail _ (.tail _ (.head _)), hi⟩

/-- The reading not taken: the law asks for the index finger and does not limit the number of prints. -/
def indexAtLeast : Norm Hand Prints := { indexFinger with deontic := .duty fun _ p => p.index = true }

theorem no_collision_if_more_allowed (h : Hand) : ¬ Collide indexAtLeast otherFinger h :=
  fun hc => hc.2.2 ⟨true, true⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1882
