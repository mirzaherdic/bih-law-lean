import BihLaw.Defeasible

/-!
# BIH-2350, cross-check (MH-2170)

Second formalization, written from the claim and the articles in `corpus/` only.

A recognised refugee or a stateless person asks for naturalisation after five years in that status. An expulsion ordered
before the status was recognised is still in force. The rulebook (FBiH rulebook čl. 27 st. 3) says it does not affect the naturalisation. The
law frees these persons from tač. b, c, f, i and j of čl. 8 st. 1 and not from tač. d, no expulsion in force.

Can the order still be in force after those five years? The ban on entry and residence runs only from the day the person
leaves BiH (state Zakon o strancima, 88/15, čl. 105 st. 6), the residence of the applicant is uninterrupted, and the order cannot
be executed while the claim for asylum is open (čl. 110 st. 4). The passages on refugee status and expulsion in the Zakon o azilu
hold no rule that ends the order on recognition. The witness therefore takes `inForce` as a fact; `no_collision_if_not_in_force`
shows that the finding rests on it.
-/

namespace BihLaw.Findings.Bih2350CrossCheck

/-- The measures the two texts name. -/
inductive MeasureKind where
  /-- The law: 'mjera sigurnosti protjerivanja stranca iz Bosne i Hercegovine, odnosno Federacije'; the rulebook: 'Rješenje o protjerivanju
  stranaca iz zemlje'. Read as one measure: čl. 24 st. 3 tač. b of the rulebook has the law's measure
  proved by the Ministarstvo sigurnosti, whose service issues these orders. -/
  | expulsion
  /-- 'zaštitna mjera udaljavanja stranca sa teritorije Bosne i Hercegovine', in both texts. -/
  | protectiveRemoval

structure Measure where
  kind : MeasureKind
  /-- Issued by a body 'uspostavljen' by the Constitution (tač. d). -/
  lawfulBody : Bool
  /-- 'prije priznavanja izbjegličkog statusa ili privremenog boravka iz humanitarnih razloga za lice bez državljanstva'. -/
  beforeRecognition : Bool
  /-- 'ova odluka još na snazi', when the application is decided. -/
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
  /-- 'u momentu podnošenja zahtjeva ima odobren boravak na teritoriji Federacije'. -/
  residenceInFederation : Bool
  measure : Option Measure
  /-- Tač. a. -/
  adult : Bool
  /-- Tač. e: a prison sentence of more than three years for an intentional offence, in the eight years. -/
  longSentence : Bool
  /-- Tač. g. -/
  criminalProceedings : Bool
  /-- Tač. g, 'osim ako se dokaz o ispunjavanju ovog uvjeta ne može razumno zahtijevati'. -/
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

/-- 'Lice bez državljanstva i lice koje ima status izbjeglice', who applied (čl. 11 st. 1; the rulebook refers to it). -/
def ApplicantUnderSpecial (s : Situation) : Prop :=
  s.applied = true ∧ (s.status = .refugee ∨ s.status = .stateless)

/-- čl. 11 st. 1: 'neprekidan boravak na teritoriji Bosne i Hercegovine u trajanju pet godina prije podnošenja zahtjeva', 's tim da u momentu podnošenja zahtjeva ima odobren boravak na teritoriji Federacije'. -/
def ResidenceMet (s : Situation) : Prop := 5 ≤ s.yearsInStatus ∧ s.residenceInFederation = true

/-- Tač. a, e, g, h, k and l of čl. 8 st. 1, which čl. 11 st. 1 keeps beside tač. d, and nothing found under st. 2. -/
def OtherConditionsMet (s : Situation) : Prop :=
  s.adult = true ∧ s.longSentence = false ∧
    (s.criminalProceedings = false ∨ s.proceedingsProofUnreasonable = true) ∧
    s.securityThreat = false ∧ s.signedStatement = true ∧ s.guarantee = true ∧ s.interestGroundFound = false

/-- Tač. d: 'da mu nije izrečena mjera sigurnosti protjerivanja stranca iz Bosne i Hercegovine, odnosno Federacije ili zaštitna mjera
udaljavanja stranca sa teritorije Bosne i Hercegovine, odnosno Federacije od nadležnog organa uspostavljenog Ustavom Bosne i
Hercegovine ili Ustavom Federacije Bosne i Hercegovine i da je ova odluka još na snazi'. The words as printed join 'nije izrečena' with 'je … još na snazi'; the
only sensible meaning is that no such measure is in force. -/
def NoMeasureInForce (s : Situation) : Prop :=
  ∀ m, s.measure = some m → ¬ (m.lawfulBody = true ∧ m.inForce = true)

/-- FBiH rulebook čl. 27 st. 3: 'Rješenje o protjerivanju stranaca iz zemlje ili zaštitna mjera udaljavanja stranaca sa teritorije Bosne i Hercegovine
koje je izdato strancu iz stava (1) ovog člana prije priznavanja izbjegličkog statusa ili privremenog boravka iz humanitarnih
razloga za lice bez državljanstva neće uticati na njegovu naturalizaciju.' St. 2 tač. b still has the ministry obtain the proof that no
measure is in force (čl. 24 st. 3 tač. b); st. 3 says what an earlier measure then means. Čl. 2 has the procedure follow the state
and the federal law, which is no clause ordering st. 3 behind them.
The provision does not ask whether the measure is still in force. It removes the measure as an
obstacle and nothing else: naturalisation is allowed where the residence and all other conditions are met. -/
def rulebook : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .fbih
        rank := .bylaw
        act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana"
        gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25"
        article := "čl. 27 st. 3" }
    enacted := 20161029
    scope := fun s => ApplicantUnderSpecial s ∧ ∃ m, s.measure = some m ∧ m.beforeRecognition = true
    deontic := .permission fun s c => c.naturalises = true ∧ ResidenceMet s ∧ OtherConditionsMet s }

/-- čl. 8 st. 1 tač. d with čl. 11 st. 1: these persons 'može steći državljanstvo Federacije bez ispunjavanja uvjeta iz člana 8. stav (1) tač.
b), c), f), i) i j) ovog zakona samo ako …'. Tač. d is not among them, so without it the authority may not naturalise. No clause
gives way to a rulebook. -/
def law : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .fbih
        rank := .law
        act := "Zakon o državljanstvu Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 34/16"
        article := "čl. 8 st. 1 tač. d, čl. 11 st. 1" }
    enacted := 20160505
    scope := ApplicantUnderSpecial
    deontic := .duty fun s c =>
      c.naturalises = true → ResidenceMet s ∧ OtherConditionsMet s ∧ NoMeasureInForce s }

/-- A refugee for six years, expelled before the recognition by an order never executed and still in force. -/
def witness : Situation :=
  { applied := true
    status := .refugee
    yearsInStatus := 6
    residenceInFederation := true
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

end BihLaw.Findings.Bih2350CrossCheck
