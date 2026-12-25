import BihLaw.Defeasible

/-!
# BIH-1705, cross-check (MH-1522)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

A foreign child under 14 with its own travel document crosses the border with an escort who is not a parent. The state
Zakon o strancima lets it cross with an escort empowered by a signed and certified power of attorney 'roditelja, zakonskog
zastupnika ili staratelja' (čl. 17 st. 3). The state Zakon o graničnoj kontroli asks for the certified consent of 'oba
roditelja, ako zajednički ostvaruju roditeljsko pravo' (čl. 45 st. 2).

**Readings**

* 'Punomoć roditelja' is grammatically either 'of a parent' or 'of the parents'. It is read as of one parent: the other
  persons in the list are in the singular; the same act writes 'ovjerenom punomoći oba roditelja' where it wants both
  (čl. 42 st. 4, foreigners' travel documents); and the rulebook made under the act speaks of 'jednog ili oba roditelja'
  as escorts and of the signature of the 'davaoca' of the power (Pravilnik o ulasku i boravku stranaca čl. 6 st. 1, 3).
* The power of attorney counts here also as a consent, in favour of harmony: the collision is only about who must sign.
* 'Ili zakonskog zastupnika' in čl. 45 st. 2 is the case where the parents do not exercise their right jointly. A parent
  of a pair who do is not 'zakonski zastupnik' there: the words 'oba roditelja' would otherwise ask for nothing.
* Čl. 45 st. 2 says 'maloljetno lice', whatever the citizenship; a foreigner is subject to the checks of that law (Zakon o
  strancima čl. 15 st. 3). That clause concerns the checks and does not say which document a child needs, so it is no
  clause of priority. Neither act has one.
-/

namespace BihLaw.Findings.Bih1705CrossCheck

/-- With whom the person travels. -/
inductive Company where
  | alone
  | parent
  /-- 'zakonski zastupnik', a guardian ('staratelj') included -/
  | legalRepresentative
  /-- 'drugo lice koje mu nije roditelj ili zakonski zastupnik' -/
  | otherPerson
  deriving DecidableEq

/-- A person about to cross the border of BiH. -/
structure Traveller where
  /-- 'stranac': not a citizen of BiH (Zakon o strancima čl. 6 tač. a, čl. 7 st. 2) -/
  foreigner : Bool
  age : Nat
  /-- 'poslovno nesposobno lice' -/
  withoutLegalCapacity : Bool
  /-- 'ima ličnu putnu ispravu' -/
  ownTravelDocument : Bool
  company : Company
  /-- both parents 'zajednički ostvaruju roditeljsko pravo' -/
  jointParentalRight : Bool
  /-- enjoys diplomatic status in BiH (Zakon o strancima čl. 124 st. 1) -/
  diplomaticStatus : Bool
  /-- applied for international protection, not yet decided (Zakon o strancima čl. 127) -/
  protectionApplicant : Bool

/-- Who signed the paper the escort carries. -/
inductive Signatory where
  /-- one parent who has the parental right, alone or with the other -/
  | oneParent
  | bothParents
  | legalRepresentative
  deriving DecidableEq

/-- Crossing with a paper: a power of attorney for the escort, which is also a consent to the journey. -/
structure Crossing where
  signedBy : Signatory
  /-- 'ovjerena' -/
  certified : Bool

def aliensSource (article : String) : Source where
  jurisdiction := .state
  rank := .law
  act := "Zakon o strancima"
  gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23"
  article := article

def borderSource (article : String) : Source where
  jurisdiction := .state
  rank := .law
  act := "Zakon o graničnoj kontroli"
  gazette := "Službeni glasnik BiH 7/25"
  article := article

/-- Čl. 124 st. 1: 'Odredbe ovog zakona … ne primjenjuju se na lica koja … uživaju diplomatski status u BiH.' -/
def diplomats : Exception Traveller where
  source := aliensSource "čl. 124 st. 1"
  holds t := t.diplomaticStatus = true

/-- Čl. 127: 'Poglavlja II., … ne primjenjuju se na podnosioca zahtjeva za međunarodnu zaštitu dok se ne odluči o njegovom
zahtjevu'. Čl. 17 is in chapter II. -/
def protectionApplicants : Exception Traveller where
  source := aliensSource "čl. 127"
  holds t := t.protectionApplicant = true

/-- Zakon o strancima čl. 17 st. 3: 'Stranac koji je mlađi od 14 godina i ima ličnu putnu ispravu može prelaziti granicu
BiH u pratnji … lica koje je opunomoćeno da ga prati uz potpisanu i ovjerenu punomoć roditelja, zakonskog zastupnika ili
staratelja'. 88/15 is of 17. 11. 2015, in force on the eighth day (čl. 146); both amending laws are earlier than 7/25. -/
def mayCrossWithPower : Norm Traveller Crossing where
  source := aliensSource "čl. 17 st. 3"
  enacted := 20151125
  scope t := t.foreigner = true ∧ t.age < 14 ∧ t.ownTravelDocument = true ∧ t.company = .otherPerson
  exceptions := [diplomats, protectionApplicants]
  deontic := .permission fun _ c => c.certified = true

/-- Zakon o graničnoj kontroli čl. 45 st. 2: 'Za prelazak državne granice maloljetno lice mlađe od 14 godina odnosno
poslovno nesposobno lice, kada putuje u pratnji drugog lica koje mu nije roditelj ili zakonski zastupnik, mora imati
ovjerenu saglasnost oba roditelja, ako zajednički ostvaruju roditeljsko pravo, ili zakonskog zastupnika.' 7/25 is of
14. 2. 2025, in force on the eighth day (čl. 85). -/
def needsBothParents : Norm Traveller Crossing where
  source := borderSource "čl. 45 st. 2"
  enacted := 20250222
  scope t := (t.age < 14 ∨ t.withoutLegalCapacity = true) ∧ t.company = .otherPerson
  deontic := .duty fun t c => c.certified = true ∧ (t.jointParentalRight = true → c.signedBy = .bothParents)

/-- A foreign child of ten with its own passport and an aunt as escort; the parents exercise their right jointly. -/
def childWithAunt : Traveller :=
  { foreigner := true, age := 10, withoutLegalCapacity := false, ownTravelDocument := true, company := .otherPerson
    jointParentalRight := true, diplomaticStatus := false, protectionApplicant := false }

/-- The law on foreigners is the special one: it leaves out citizens of BiH. -/
theorem aliens_special : PrevailsBy .specialis mayCrossWithPower needsBothParents :=
  ⟨rfl, rfl, fun _ h => ⟨.inl h.2.1, h.2.2.2⟩,
    { childWithAunt with foreigner := false }, ⟨.inl (by decide), rfl⟩, fun h => Bool.noConfusion h.1⟩

/-- The border control law is the later one. -/
theorem border_later : PrevailsBy .posterior needsBothParents mayCrossWithPower :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- Witness: `childWithAunt`, whose aunt carries a power of attorney signed by the mother alone and certified. The law on
foreigners lets the child cross; the border control law asks for the father's certified consent too. The earlier law is
the special one and the later law the general one, so the rules of priority point opposite ways and settle nothing. -/
theorem conflict : GenuineConflict mayCrossWithPower needsBothParents := by
  refine ⟨childWithAunt, ⟨⟨⟨rfl, by decide, rfl, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨.inl (by decide), rfl⟩, ⟨.oneParent, true⟩, rfl, ?_⟩,
    unsettled_specialis_posterior aliens_special border_later⟩
  · intro e he
    simp only [mayCrossWithPower, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> exact Bool.noConfusion
  · intro h
    exact Signatory.noConfusion (h.2 rfl)

/-- Control: where the parents do not exercise the right jointly, whatever the first law allows the second accepts. -/
theorem no_clash_without_joint_right (t : Traveller) (h : t.jointParentalRight = false) :
    ¬ Collide mayCrossWithPower needsBothParents t := by
  rintro ⟨_, _, c, hc, hn⟩
  exact hn ⟨hc, fun h' => by rw [h] at h'; exact Bool.noConfusion h'⟩

end BihLaw.Findings.Bih1705CrossCheck
