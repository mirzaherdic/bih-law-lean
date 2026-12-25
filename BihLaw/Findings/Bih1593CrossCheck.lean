import BihLaw.Defeasible

/-!
# BIH-1593, cross-check (MH-1461)

Second, blind formalization of BIH-1593: from which day the appeal period runs when the inspector's decision
against an unknown investor is posted on the notice board. Written from the claim and the articles in `corpus/`
only, before opening the first module or the finding's explanation.

## The texts

**The cantonal law** (Zakon o prostornom uređenju; Službene novine Srednjobosanskog kantona 11/14, 1/25):

* čl. 106 st. 1: "Ako je investitor koji obavlja građenje protivno propisima nepoznat, ili ako je nepoznata boravišta,
  inspektor će odgovarajuće rješenje i zaključak o dopuštenju izvršenja oglasiti na oglasnoj ploči i staviti na
  građevinu koja se gradi."
* čl. 106 st. 2: "Obaveza izvršenja pismena iz stava (1) ovoga člana, kao i rok za žalbu počinje teći od dana njihova
  objavljivanja na oglasnoj ploči, odnosno na građevini koja se gradi."
* čl. 102 st. 3: the regulations on administrative procedure apply in inspection supervision "ako odredbama ovoga
  zakona nije drugačije utvrđeno". čl. 103 st. 1: an appeal "u roku od osam dana od dana prijema rješenja".

**The FBiH Zakon o upravnom postupku** (ZUP; Službene novine Federacije BiH 2/98, 48/99, 61/22):

* čl. 1 st. 1: "Po ovom zakonu dužni su postupati organi uprave Federacije … i organi uprave kantona, kao i
  gradske i općinske službe za upravu … kad u upravnim stvarima, neposredno primjenjujući propise, rješavaju o
  pravima, obavezama ili pravnim interesima građana, pravnih lica ili drugih stranaka." st. 2: cantons may adopt
  "dopunska pravila upravnog postupka, koja moraju biti sukladna ovom zakonu".
* čl. 2: single questions of procedure may be regulated differently "samo izuzetno, posebnim federalnim zakonom".
* čl. 92: "Ako se radi o osobi ili više osoba koje organu nisu poznate ili koje se ne mogu odrediti, dostavljanje
  pismena će se izvršiti javnim priopćenjem na oglasnoj tabli organa koji je pismeno izdao. Smatra se da je
  dostavljanje pismena izvršeno poslije isteka 15 dana od dana isticanja priopćenja na oglasnoj tabli, ako organ
  koji je pismeno izdao ne odredi duži rok."
* čl. 227 st. 2: "Rok za žalbu za svaku osobu i za svaki organ kojima se rješenje dostavlja računa se od dana
  dostavljanja rješenja."

## Readings

* **Unknown person, not unknown residence.** The cantonal rule covers both. ZUP čl. 92 covers only a person the
  authority does not know or cannot determine; a known person of unknown residence gets a temporary representative
  (čl. 85 st. 2, čl. 54). The conflict is shown for the unknown investor only.
* **The federal special law does not reach the case.** The federal Zakon o prostornom planiranju i korištenju
  zemljišta na nivou Federacije Bosne i Hercegovine, čl. 96, has the same rule as the cantonal one (the appeal
  period runs "od dana objavljivanja rješenja i zaključka na oglasnoj tabli"), and ZUP čl. 2 allows a federal law to
  do so. It addresses only the "federalni građevinski inspektor". It is an `Exception` to the ZUP norm here; the
  witness is a decision of an inspector acting under the cantonal law.
* **The federal inspection law** (Zakon o inspekcijama, čl. 133 to 135) provides for delivery by hand and by post,
  and has no rule for an unknown person; its čl. 81 st. 1 leaves the rest to the ZUP.
* **"Odnosno na građevini".** St. 2 names the posting on the board "odnosno" on the building. Both postings are
  required (st. 1) and the text does not say which day counts if they differ. The reading kindest to compliance is
  used: either day satisfies the cantonal rule. The witness has both on one day.
* **Which board.** St. 1 says only "na oglasnoj ploči"; the witness is posted on the board of the issuing authority,
  as ZUP čl. 92 requires, which satisfies both.
* **Within the cantonal law** čl. 106 st. 2 is the special rule for the unknown investor beside čl. 103 st. 1 (eight
  days from receipt). The length of the period is not in issue.
* **Counting.** The conduct is the day from which the period is counted. ZUP čl. 98 st. 2 (the day of delivery is
  not counted in) shifts both sides alike, so it is left out.
* **No clause decides.** The ZUP yields to federal special laws only. Its čl. 227 st. 1 ("ako zakonom nije drugačije
  određeno") concerns the length of the period, not st. 2. Čl. 102 st. 3 of the
  cantonal law gives its own rules precedence over the ZUP; a canton cannot make the federal law yield, as the ZUP
  binds cantonal authorities by its own čl. 1 and 2, so this is not a `yields` of the ZUP.
  The norms are of two legal orders, so *lex specialis* and *lex posterior* do not settle them.
-/

namespace BihLaw.Findings.Bih1593CrossCheck

open BihLaw

/-- What the authority knows of the investor. -/
inductive Investor where
  /-- known, with a known residence -/
  | known
  /-- not known to the authority, or cannot be determined -/
  | unknownPerson
  /-- known, but the residence is unknown -/
  | unknownResidence
  deriving DecidableEq, Repr

/-- Whose decision it is. -/
inductive Issuer where
  /-- an inspector acting under the cantonal law -/
  | cantonalLawInspector
  /-- the federal building inspector -/
  | federalInspector
  deriving DecidableEq, Repr

/-- An inspector's decision (rješenje) in supervision of building, open to appeal. Days are numbered on one
calendar. -/
structure Situation where
  issuer : Issuer
  investor : Investor
  /-- the building is contrary to the regulations -/
  unlawfulBuilding : Bool
  /-- the decision is also placed on the building -/
  placedOnBuilding : Bool
  /-- the day it was placed there -/
  buildingDay : Nat
  /-- the decision is posted on the notice board of the authority that issued it -/
  postedOnBoard : Bool
  /-- the day it was posted there -/
  boardDay : Nat
  /-- the days for delivery by posting the issuing authority set, 0 if it set none (ZUP čl. 92) -/
  daysSet : Nat

/-- The day from which the appeal period is counted. -/
structure Conduct where
  periodFrom : Nat

def cantonalLaw (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o prostornom uređenju",
    gazette := "Službene novine Srednjobosanskog kantona 11/14, 1/25", article }

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- čl. 106 st. 2: "… rok za žalbu počinje teći od dana njihova objavljivanja na oglasnoj ploči, odnosno na
građevini koja se gradi." Conditions (st. 1): an inspector under this law; an investor who builds against the
regulations and is unknown or of unknown residence; the decision posted on the board and placed on the building. -/
def fromPosting : Norm Situation Conduct :=
  { source := cantonalLaw "čl. 106 st. 2"
    scope := fun s => s.issuer = .cantonalLawInspector ∧
      (s.investor = .unknownPerson ∨ s.investor = .unknownResidence) ∧
      s.unlawfulBuilding = true ∧ s.placedOnBuilding = true ∧ s.postedOnBoard = true
    deontic := .duty fun s c => c.periodFrom = s.boardDay ∨ c.periodFrom = s.buildingDay }

/-- ZUP čl. 92: the days after which posting counts as delivery: 15, or more if the authority sets a longer
period ("ako organ … ne odredi duži rok"). -/
def deliveryDays (s : Situation) : Nat := max 15 s.daysSet

/-- The day the delivery by posting is deemed made (ZUP čl. 92). -/
def deliveryDay (s : Situation) : Nat := s.boardDay + deliveryDays s

/-- ZUP čl. 227 st. 2 with čl. 92, 1 st. 1: the decision of an administrative authority of the Federation, a canton
or a municipality (every `Issuer`) against a person the authority does not know, posted on its notice board. The
appeal period is counted from the day of delivery. Exception: the federal building inspector's decisions, under
čl. 96 of the federal special law (ZUP čl. 2). -/
def fromDelivery : Norm Situation Conduct :=
  { source := zup "čl. 227 st. 2"
    scope := fun s => s.investor = .unknownPerson ∧ s.postedOnBoard = true
    exceptions := [
      { source :=
          { jurisdiction := .fbih, rank := .law,
            act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
            gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
            article := "čl. 96" }
        holds := fun s => s.issuer = .federalInspector }]
    deontic := .duty fun s c => c.periodFrom = deliveryDay s }

/-- The witness: an inspector acting under the cantonal law orders an unknown investor to stop unlawful building.
The decision is posted on the
inspection authority's notice board and placed on the building on day 100; the authority sets no longer period for delivery. -/
def witness : Situation :=
  { issuer := .cantonalLawInspector, investor := .unknownPerson, unlawfulBuilding := true,
    placedOnBuilding := true, buildingDay := 100,
    postedOnBoard := true, boardDay := 100, daysSet := 0 }

/-- In the witness the two rules clash: the cantonal law counts the appeal period from day 100, the ZUP from day
115, when the delivery is deemed made. Both govern it: the investor is unknown, the building unlawful, and the
decision posted. No rule settles which prevails. -/
theorem conflict : GenuineConflict fromPosting fromDelivery := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [fromPosting, witness])
  · refine ⟨by simp [fromDelivery, witness], ?_⟩
    intro e he
    simp only [fromDelivery, List.mem_singleton] at he
    subst he
    simp [witness]
  · intro c ⟨h₁, h₂⟩
    simp only [witness, deliveryDay, deliveryDays] at h₁ h₂
    omega
  · exact unsettled_of_order_ne (by simp [fromPosting, fromDelivery, cantonalLaw, zup])
      (fun h => h) (fun h => h)

/-- The clash is not special to the witness: it arises whenever the decision is placed on the building less than 15
days after it is posted on the board, whatever longer period the authority sets. -/
theorem always_clash (s : Situation) (h : s.buildingDay < s.boardDay + 15) :
    Deontic.Clash fromPosting.deontic fromDelivery.deontic s := by
  intro c ⟨h₁, h₂⟩
  have : 15 ≤ deliveryDays s := Nat.le_max_left _ _
  simp only [deliveryDay] at h₁ h₂
  omega

end BihLaw.Findings.Bih1593CrossCheck
