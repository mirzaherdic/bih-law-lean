import BihLaw.Defeasible

/-!
# BIH-2349, cross-check (MH-2170)

Second formalization, written from the claim and the articles in `corpus/` only.

A recognised refugee or a stateless person asks for naturalisation after five years in that status. An expulsion ordered
before the status was recognised is still in force. The rulebook (state evidence rulebook čl. 7 st. 2) says it does not affect the naturalisation. The
law frees these persons from tač. b, c, f, i and j of čl. 9 st. 1 and not from tač. d, no expulsion in force.

Can the order still be in force after those five years? The ban on entry and residence runs only from the day the person
leaves BiH (state Zakon o strancima, 88/15, čl. 105 st. 6), the residence of the applicant is uninterrupted, and the order cannot
be executed while the claim for asylum is open (čl. 110 st. 4). The passages on refugee status and expulsion in the Zakon o azilu
hold no rule that ends the order on recognition. The witness therefore takes `inForce` as a fact; `no_collision_if_not_in_force`
shows that the finding rests on it.
-/

namespace BihLaw.Findings.Bih2349CrossCheck

/-- The measures the two texts name. -/
inductive MeasureKind where
  /-- The law: 'mjera sigurnosti protjerivanja stranaca iz zemlje'; the rulebook: 'Rješenje o protjerivanju
  stranaca iz zemlje'. Read as one measure: čl. 2 of the rulebook has
  the 'mjera protjerivanja iz zemlje' proved by the Služba za strance, which issues these orders. -/
  | expulsion
  /-- 'zaštitna mjera udaljavanja stranca sa teritorije Bosne i Hercegovine', in both texts (the law prints 'udaljivanja stranaca'). -/
  | protectiveRemoval

structure Measure where
  kind : MeasureKind
  /-- Issued by a body 'uspostavljen' by the Constitution (tač. d). -/
  lawfulBody : Bool
  /-- 'prije priznavanja izbjegličkog statusa ili privremenog boravka iz humanitarnih razloga za lice bez državljanstva'. -/
  beforeRecognition : Bool
  /-- 'ova odluka još uvijek na snazi', when the application is decided. -/
  inForce : Bool

inductive Status where
  | refugee
  | stateless
  | other

/-- An application for naturalisation as it stands when it is decided. -/
structure Situation where
  applied : Bool
  status : Status
  /-- Years of uninterrupted residence in BiH in that status before the application. -/
  yearsInStatus : Nat
  measure : Option Measure
  /-- Tač. a. -/
  adult : Bool
  /-- Tač. e: a prison sentence of more than three years for an intentional offence, in the eight years. -/
  longSentence : Bool
  /-- Tač. g. -/
  criminalProceedings : Bool
  /-- Tač. g, 'osim ako se dokaz o ispunjavanju ovog uslova ne može razumno zahtijevati'. -/
  proceedingsProofUnreasonable : Bool
  /-- Tač. h, as the security agency reports. -/
  securityThreat : Bool
  /-- Tač. k. -/
  signedStatement : Bool
  /-- Tač. l. -/
  guarantee : Bool
  /-- St. 2: the authority has found security, public order or another interest of the state against it. -/
  interestGroundFound : Bool

/-- The decision on the application. -/
structure Conduct where
  naturalises : Bool

/-- 'Lice bez državljanstva i lice koje ima status izbjeglice', who applied (čl. 12 st. 1; the rulebook refers to it). -/
def ApplicantUnderSpecial (s : Situation) : Prop :=
  s.applied = true ∧ (s.status = .refugee ∨ s.status = .stateless)

/-- čl. 12 st. 1: 'neprekidan boravak na teritoriji Bosne i Hercegovine u trajanju od pet godina prije podnošenja zahtjeva'. -/
def ResidenceMet (s : Situation) : Prop := 5 ≤ s.yearsInStatus

/-- Tač. a, e, g, h, k and l of čl. 9 st. 1, which čl. 12 st. 1 keeps beside tač. d, and nothing found under st. 2. -/
def OtherConditionsMet (s : Situation) : Prop :=
  s.adult = true ∧ s.longSentence = false ∧
    (s.criminalProceedings = false ∨ s.proceedingsProofUnreasonable = true) ∧
    s.securityThreat = false ∧ s.signedStatement = true ∧ s.guarantee = true ∧ s.interestGroundFound = false

/-- Tač. d: 'da mu nije izrečena mjera sigurnosti protjerivanja stranaca iz zemlje ili zaštitna mjera udaljivanja stranaca sa teritorije
Bosne i Hercegovine od strane organa čiji je legalitet uspostavljen Ustavom i da je ova odluka još uvijek na snazi'. The words as printed join 'nije izrečena' with 'je … još uvijek na snazi'; the
only sensible meaning is that no such measure is in force. -/
def NoMeasureInForce (s : Situation) : Prop :=
  ∀ m, s.measure = some m → ¬ (m.lawfulBody = true ∧ m.inForce = true)

/-- state evidence rulebook čl. 7 st. 2: 'Rješenje o protjerivanju stranaca iz zemlje ili zaštitna mjera udaljavanja stranaca sa teritorije BiH, koje je izdato
strancu iz stava (1), prije priznavanja izbjegličkog statusa ili privremenog boravka iz humanitarnih razloga za lice bez
državljanstva, neće uticati na njegovu naturalizaciju.' St. 1 is on applicants under 'člana 11a.', now čl. 12.
The provision does not ask whether the measure is still in force. It removes the measure as an
obstacle and nothing else: naturalisation is allowed where the residence and all other conditions are met. -/
def rulebook : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .state
        rank := .bylaw
        act := "Pravilnik o preciziranju dokaza o ispunjavanju uvjeta za sticanje državljanstva Bosne i Hercegovine naturalizacijom i olakšanom naturalizacijom"
        gazette := "Službeni glasnik BiH 7/14"
        article := "čl. 7 st. 2" }
    enacted := 20140129
    scope := fun s => ApplicantUnderSpecial s ∧ ∃ m, s.measure = some m ∧ m.beforeRecognition = true
    deontic := .permission fun s c => c.naturalises = true ∧ ResidenceMet s ∧ OtherConditionsMet s }

/-- čl. 9 st. 1 tač. d with čl. 12 st. 1: these persons 'može steći državljanstvo BiH, bez ispunjavanja uslova iz člana 9. stav (1) tač.
b), c), f), i) i j), samo ako …'. Tač. d is not among them, so without it the authority may not naturalise. No clause
gives way to a rulebook. -/
def law : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .state
        rank := .law
        act := "Zakon o državljanstvu Bosne i Hercegovine"
        gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
        article := "čl. 9 st. 1 tač. d, čl. 12 st. 1" }
    scope := ApplicantUnderSpecial
    deontic := .duty fun s c =>
      c.naturalises = true → ResidenceMet s ∧ OtherConditionsMet s ∧ NoMeasureInForce s }

/-- A refugee for six years, expelled before the recognition by an order never executed and still in force. -/
def witness : Situation :=
  { applied := true
    status := .refugee
    yearsInStatus := 6
    measure := some { kind := .expulsion, lawfulBody := true, beforeRecognition := true, inForce := true }
    adult := true
    longSentence := false
    criminalProceedings := false
    proceedingsProofUnreasonable := false
    securityThreat := false
    signedStatement := true
    guarantee := true
    interestGroundFound := false }

/-- The same with the protective measure, which both texts name in the same words. -/
def witnessProtective : Situation :=
  { witness with
    measure := some { kind := .protectiveRemoval, lawfulBody := true, beforeRecognition := true, inForce := true } }

theorem unsettled : ¬ Settled rulebook law ∧ ¬ Settled law rulebook :=
  unsettled_of_rank_ne (by simp [rulebook, law]) (fun h => h) (fun h => h)

/-- An adult refugee has lived in BiH for six years since the recognition and meets every other condition. The expulsion
ordered before the recognition was never executed and is in force. The rulebook lets the authority naturalise him or her
all the same; the law forbids it, since tač. d is kept. A bylaw against the law it implements: nothing settles the pair. -/
theorem conflict : GenuineConflict rulebook law := by
  refine ⟨witness, ⟨⟨⟨⟨rfl, Or.inl rfl⟩, _, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, Or.inl rfl⟩, ?_⟩, ⟨true⟩, ?_, ?_⟩, unsettled⟩
  · intro e he; cases he
  · intro e he; cases he
  · simp [ResidenceMet, OtherConditionsMet, witness]
  · intro h
    exact (h rfl).2.2 _ rfl ⟨rfl, rfl⟩

/-- The same for the protective measure, so the finding does not rest on reading 'mjera sigurnosti protjerivanja' as the
administrative order. -/
theorem conflict_protective : GenuineConflict rulebook law := by
  refine ⟨witnessProtective, ⟨⟨⟨⟨rfl, Or.inl rfl⟩, _, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, Or.inl rfl⟩, ?_⟩, ⟨true⟩, ?_, ?_⟩, unsettled⟩
  · intro e he; cases he
  · intro e he; cases he
  · simp [ResidenceMet, OtherConditionsMet, witnessProtective, witness]
  · intro h
    exact (h rfl).2.2 _ rfl ⟨rfl, rfl⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails law rulebook witness := by
  have hl : law.applies witness := ⟨⟨rfl, Or.inl rfl⟩, by intro e he; cases he⟩
  have hr : rulebook.applies witness := ⟨⟨⟨rfl, Or.inl rfl⟩, _, rfl, rfl⟩, by intro e he; cases he⟩
  exact (superior_beats_posterior (a := law) (b := rulebook) rfl
    (by simp [Rank.Above, Rank.level, rulebook, law]) (fun h => h) (fun h => h) hl hr).2

/-- Control: a measure no longer in force is no obstacle under the law either, and nothing collides. -/
theorem no_collision_if_not_in_force (s : Situation) (h : NoMeasureInForce s) : ¬ Collide rulebook law s := by
  rintro ⟨_, _, c, hc, hn⟩
  exact hn fun _ => ⟨hc.2.1, hc.2.2, h⟩

end BihLaw.Findings.Bih2349CrossCheck
