import BihLaw.Defeasible

/-!
# BIH-1947 (rejected): two inspections of every registry a year (FBiH rulebook on inspection of registers čl. 3 st. 2) and registries left out of the programme (čl. 10a st. 4)

Rejected in MH-1403. Pravilnik o sadržaju, načinu i postupku vršenja inspekcijskog nadzora u oblasti matičnih knjiga (Službene novine Federacije BiH 63/12,
101/13, 1/21).

* Čl. 3 st. 2: 'Kantonalni inspektori … dužni su najmanje dva puta u toku godine izvršiti inspekcijski nadzor u općinskim i gradskim službama … (matični
  ured), osim u slučajevima iz člana 10a. stav (4) ovog pravilnika, kada se inspekcijski nadzor može vršiti jednom u toku godine u pojedinim subjektima
  nadzora.'
* Čl. 10a st. 4: 'Ukoliko analiza ukaže da … ne postoje okolnosti koje ukazuju na mogućnost nastanka štetnih posljedica …, u tom slučaju kantonalni, odnosno
  federalni inspektor može programom inspekcijskog nadzora … da izostavi pojedine općinske, odnosno gradske službe …'.
* Čl. 10a st. 5: a service 'koji nije obuhvaćen inspekcijskim nadzorom u programu' reports on its work 'u kalendarskoj godini za koju nije izvršen
  inspekcijski nadzor'.

**Reading followed.** 'Osim u slučajevima iz člana 10a. stav (4)' takes these cases out of the duty 'dužni su'. What follows, 'može vršiti jednom', is a
permission: a single inspection is enough where one is made. It sets no new minimum. Čl. 10a st. 5 confirms it, since it reckons with a calendar year
without inspection. Both provisions were inserted by 1/21 and refer to each other. Then nothing clashes (`not_genuine`).

**Reading not followed.** In the excepted cases one inspection a year stays due: a genuine conflict (`genuine_if_one_is_due`).
-/

namespace BihLaw.Findings.Bih1947

open BihLaw

/-- A municipal or city registry in a calendar year. -/
structure Registry where
  /-- the analysis of čl. 10a shows no circumstances that point to possible harm (čl. 10a st. 4) -/
  noRisk : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o sadržaju, načinu i postupku vršenja inspekcijskog nadzora u oblasti matičnih knjiga",
    gazette := "Službene novine Federacije BiH 63/12, 101/13, 1/21", article }

/-- Čl. 3 st. 2, 'osim u slučajevima iz člana 10a. stav (4)'. -/
def exceptNoRisk : Exception Registry :=
  { source := src "čl. 3 st. 2", holds := fun r => r.noRisk = true }

/-- Čl. 3 st. 2 (quoted above): at least two inspections in the year. The conduct is the number of inspections made. -/
def twiceAYear : Norm Registry Nat :=
  { source := src "čl. 3 st. 2"
    scope := fun _ => True
    exceptions := [exceptNoRisk]
    deontic := .duty fun _ n => 2 ≤ n }

/-- Čl. 10a st. 4 (quoted above): the registry may be left out of the year's programme, so that any number of inspections, also none, is allowed. -/
def leftOut : Norm Registry Nat :=
  { source := src "čl. 10a st. 4"
    scope := fun r => r.noRisk = true
    deontic := .permission fun _ _ => True }

/-- **BIH-1947 is no conflict**: where čl. 10a st. 4 applies, čl. 3 st. 2 has taken the case out of its duty. -/
theorem not_genuine : ¬ GenuineConflict leftOut twiceAYear :=
  fun ⟨_, hg⟩ => not_genuine_of_defeated (Or.inr ⟨exceptNoRisk, by simp [twiceAYear], hg.1.1.1⟩) hg

/-- Čl. 3 st. 2 read as leaving one inspection due in the excepted cases (not followed). -/
def onceStillDue : Norm Registry Nat :=
  { source := src "čl. 3 st. 2"
    scope := fun r => r.noRisk = true
    deontic := .duty fun _ n => 1 ≤ n }

/-- What the other reading gives. Witness: a registry without risk that is not inspected in the year. -/
theorem genuine_if_one_is_due : GenuineConflict leftOut onceStillDue :=
  ⟨⟨true⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, 0, trivial, Nat.not_succ_le_zero 0⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih1947
