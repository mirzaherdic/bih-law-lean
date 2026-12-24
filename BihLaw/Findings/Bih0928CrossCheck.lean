import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0928, cross-check (MH-1196)

Second formalization, written without reading `BihLaw.Findings.Bih0928` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

**Canton.** Zakon o prostornom uređenju (4/04, 4/14, 16/25):

* čl. 84 st. 1: "Ako je investitor koji obavlja gradnju protivno propisima nepoznat, ili ako je nepoznatog
  boravišta, inspektor će odgovarajuće rješenje i zaključak o dozvoli izvršenja oglasiti na oglasnoj ploči i
  izvješće o tome staviti na građevinu koja se gradi."
* st. 2: "Obveza izvršenja ovih pismena, kao i rok za žalbu počinje teći od dana njihovog objavljivanja na
  oglasnoj ploči."
* čl. 81 st. 1: "U postupku inspekcijskog nadzora primjenjuju se propisi o upravnom postupku, ako odredbama ovoga
  Zakona nije drugačije utvrđeno." The act gives itself precedence; it yields to nothing.
* čl. 81 st. 3 counts the ordinary appeal period "od dana prijama rješenja"; čl. 84 st. 2 is the special rule.

**Federation.** Zakon o upravnom postupku (2/98, 48/99, 61/22):

* čl. 1 st. 1 binds cantonal bodies and municipal services deciding administrative matters; st. 2: cantonal
  supplementary rules "moraju biti sukladna ovom zakonu"; čl. 2: departures only "posebnim federalnim zakonom".
* čl. 92: "Ako se radi o osobi ili više osoba koje organu nisu poznate ili koje se ne mogu odrediti, dostavljanje
  pismena će se izvršiti javnim priopćenjem na oglasnoj tabli organa koji je pismeno izdao. Smatra se da je
  dostavljanje pismena izvršeno poslije isteka 15 dana od dana isticanja priopćenja na oglasnoj tabli, ako organ
  koji je pismeno izdao ne odredi duži rok."
* čl. 227 st. 2: "Rok za žalbu za svaku osobu i za svaki organ kojima se rješenje dostavlja računa se od dana
  dostavljanja rješenja."  Only st. 1 (the length of the period) says "ako zakonom nije drugačije određeno".

**Readings.** A known investor of unknown residence is not a person "koje organu nisu poznate": čl. 85 st. 2 gives
them a temporary representative. That half of čl. 84 st. 1 is in the cantonal scope and outside the federal one.
-/

namespace BihLaw.Findings.Bih0928CrossCheck

open BihLaw

/-- What the inspector knows of the investor. -/
inductive Investor where
  | known
  /-- "nepoznatog boravišta": identified, whereabouts unknown -/
  | residenceUnknown
  /-- "nepoznat"; "osoba koja organu nije poznata ili se ne može odrediti" -/
  | unknown
  deriving Repr, DecidableEq

/-- A decision (rješenje) of an urban-planning inspector in Hercegovačko-neretvanski kanton. -/
structure Decision where
  investor : Investor
  /-- the investor builds "protivno propisima" -/
  illegalConstruction : Bool
  /-- the decision was announced on the notice board of the issuing body -/
  posted : Bool
  /-- the days the body set beyond the 15 of čl. 92 ("ako organ … ne odredi duži rok") -/
  extraDays : Nat

def hnk (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o prostornom uređenju"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25", article }

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o upravnom postupku"
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- Canton čl. 84 st. 1–2: an investor building against the regulations, unknown or of unknown residence; the
decision posted on the board. The appeal period starts "od dana njihovog objavljivanja na oglasnoj ploči". -/
def fromPosting : Norm Decision Nat :=
  { source := hnk "čl. 84 st. 2"
    scope := fun d => d.illegalConstruction = true ∧
      (d.investor = .unknown ∨ d.investor = .residenceUnknown) ∧ d.posted = true
    deontic := .duty fun _ day => day = 0 }

/-- ZUP čl. 227 st. 2 with čl. 92: a person the body does not know, served by posting. The period is counted from
delivery, which is deemed made after 15 days from the posting, or the longer time the body set. Conduct: the day
from which the period is counted, in days after the posting (0 = the day of posting), as in `fromPosting`. -/
def fromDelivery : Norm Decision Nat :=
  { source := zup "čl. 227 st. 2"
    scope := fun d => d.investor = .unknown ∧ d.posted = true
    deontic := .duty fun d day => 15 + d.extraDays ≤ day }

/-- The two start days differ for every decision both norms govern, whatever longer time the body set. -/
theorem collide (d : Decision) (ha : fromPosting.applies d) (hb : fromDelivery.applies d) :
    Collide fromPosting fromDelivery d := by
  refine ⟨ha, hb, ?_⟩
  intro day ⟨h0, h15⟩
  simp only at h0 h15
  omega

/-- The inspector orders an unknown person to stop an illegal construction and posts the decision on the body's
board. The cantonal law starts the appeal period that day; under the ZUP the decision is not yet delivered, and the
period cannot start for another 15 days. Two legal orders; neither norm yields. -/
def witness : Decision :=
  { investor := .unknown, illegalConstruction := true, posted := true, extraDays := 0 }

theorem conflict : GenuineConflict fromPosting fromDelivery :=
  ⟨witness,
    collide witness
      (Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl⟩)
      (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩),
    unsettled_of_order_ne (by simp [fromPosting, fromDelivery, hnk, zup]) (fun h => h) (fun h => h)⟩

/-- Control: a known investor of unknown residence is outside čl. 92 of the ZUP (čl. 85 st. 2 governs). -/
theorem residence_unknown_outside (d : Decision) (h : d.investor = .residenceUnknown) :
    ¬ fromDelivery.applies d := by
  intro ⟨⟨hu, _⟩, _⟩
  rw [h] at hu
  cases hu

end BihLaw.Findings.Bih0928CrossCheck
