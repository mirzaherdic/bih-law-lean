import BihLaw.Findings.Bih2396CrossCheck

/-!
# BIH-2398, cross-check (MH-2199)

Second formalization, written from the articles before the first one was opened.

* Zakon o fitofarmaceutskim sredstvima Bosne i Hercegovine (49/04), čl. 60 st. 2: an individual who does an act of st. 1 'u
  vezi sa samostalnim obavljanjem djelatnosti' is fined 250 to 50.000 KM.
* State Zakon o prekršajima, čl. 19 st. 5: a law may lay down at most 20.000 KM for a misdemeanour an individual commits
  'obavljajući samostalnu poslovnu djelatnost' (`Bih2396CrossCheck.maxFineBusiness`, with the reading of čl. 19 explained
  there).

**The two descriptions of the offender.** 'U vezi sa samostalnim obavljanjem djelatnosti' is read as the entrepreneur of
st. 5: the article's title names 'samostalni poduzetnici pojedinci', and čl. 62 has fines of its own for other individuals.
Were it wider, an act connected with the business but not done in carrying it on would fall under st. 3, whose limit for a
natural person is lower still (10.000 KM): `conflict_outside_business`.

After the comparison (MH-2199) only comments changed. The first module compares a wider čl. 60 st. 2, taken whole, with st. 5
alone: the conditions then cross and the later law prevails (`Bih2398.settled_if_wider`). `conflict_outside_business` divides
it by offender instead. So on the wider reading the result depends on that division; both modules rest on the narrower one.
-/

namespace BihLaw.Findings.Bih2398CrossCheck

open BihLaw.Patterns BihLaw.Findings.Bih2396CrossCheck

/-- The facts čl. 60 st. 2 asks for. -/
structure Ffs where
  /-- An act of čl. 60 st. 1 ('ako izvrši radnju iz prethodnog stava'). -/
  act60 : Bool
  /-- The act is connected with the individual's independent business (used only by the wider reading). -/
  connected : Bool

def ffsSource : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o fitofarmaceutskim sredstvima Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 49/04"
    article := "čl. 60 st. 2" }

/-- čl. 60 st. 2: 'Novčanom kaznom od 250 KM do 50.000 KM kaznit će se za prekršaj pojedinac, ako izvrši radnju iz
prethodnog stava u vezi sa samostalnim obavljanjem djelatnosti.' Conditions: an individual in independent business; an act
of st. 1; it stands in a law; a fine is imposed. 49/04 was published on 2 November 2004 and came into force on the eighth
day (čl. 67). -/
def ffsFine : Norm (Case Ffs) Fine :=
  { source := ffsSource
    enacted := 20041110
    scope := fun s => s.offender = .samostalniPoduzetnik ∧ s.byLaw = true ∧ s.imposing = true ∧ s.facts.act60 = true
    deontic := .permission fun _ c => km 250 ≤ c ∧ c ≤ km 50000 }

/-- A sole trader who sells plant protection products that are not registered (čl. 60 st. 1 tač. a). -/
def witness : Case Ffs :=
  { offender := .samostalniPoduzetnik, byLaw := true, taxOrCustoms := false, imposing := true, facts := ⟨true, true⟩ }

theorem collide : Collide ffsFine maxFineBusiness witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, rfl⟩, by simp [ffsFine]⟩, ⟨⟨rfl, rfl⟩, by simp [maxFineBusiness, taxFines, witness]⟩, ?_⟩
  exact ⟨km 50000, by decide, by show ¬ (km 50000 ≤ highest .samostalniPoduzetnik); decide⟩

theorem ffs_narrower : MoreSpecific ffsFine maxFineBusiness := by
  refine ⟨fun t h => ⟨h.2.1, h.1⟩, ⟨{ witness with facts := ⟨false, true⟩ }, ⟨rfl, rfl⟩, ?_⟩⟩
  intro h
  exact absurd h.2.2.2 (by decide)

/-- **The conflict.** A sole trader sells unregistered plant protection products. Čl. 60 st. 2 allows a fine of 50.000 KM;
the misdemeanour law stops at 20.000 KM for that person. The special law is the earlier one, the general law the later one,
and neither says which prevails. -/
theorem conflict : GenuineConflict ffsFine maxFineBusiness :=
  genuine_of_special_earlier witness collide rfl rfl (by decide) ffs_narrower (by decide) (by decide)

/-- Control: if čl. 19 speaks only to whoever lays a fine down, nothing collides. -/
theorem no_conflict_if_legislator_only : ¬ GenuineConflict ffsFine (legislatorOnly maxFineBusiness) :=
  not_genuine_legislatorOnly fun _ h => h.2.2.1

/-- The part of a wider čl. 60 st. 2 that st. 5 would not reach: a natural person whose act is only connected with the
business. -/
def ffsFineConnected : Norm (Case Ffs) Fine :=
  { ffsFine with
    scope := fun s => s.offender = .fizickoLice ∧ s.facts.connected = true ∧ s.byLaw = true ∧ s.imposing = true ∧
      s.facts.act60 = true }

/-- Control: on the wider reading the rest of čl. 60 st. 2 meets čl. 19 st. 3 (10.000 KM), if it is
compared by itself. -/
theorem conflict_outside_business : GenuineConflict ffsFineConnected maxFine := by
  let w : Case Ffs := { witness with offender := .fizickoLice }
  refine genuine_of_special_earlier w ?_ rfl rfl (by decide) ?_ (by decide) (by decide)
  · refine ⟨⟨⟨rfl, rfl, rfl, rfl, rfl⟩, by simp [ffsFineConnected, ffsFine]⟩,
      ⟨⟨rfl, by decide⟩, by simp [maxFine, taxFines, w, witness]⟩, ?_⟩
    exact ⟨km 50000, by decide, by show ¬ (km 50000 ≤ highest .fizickoLice); decide⟩
  · refine ⟨fun t h => ⟨h.2.2.1, by rw [h.1]; decide⟩, ⟨{ w with offender := .pravnoLice }, ⟨rfl, by decide⟩, ?_⟩⟩
    intro h
    exact absurd h.1 (by decide)

end BihLaw.Findings.Bih2398CrossCheck
