import BihLaw.Defeasible

/-!
# BIH-4396: a demobilised veteran of Tuzlanski kanton whose earlier priority job ended with severance pay (**rejected**: the canton closes only its own priority, the federal one stays)

Formalized in MH-3754.

* Cantonal law on supplementary rights (Cyrillic, 8/26) čl. 14 st. 1: 'Незапослено лице из члана 1. ставови (1) и (2) овог закона, има приоритет приликом запошљавања'. St. 2: '**Право из става (1) овог члана** не може остварити лице, којем
  је радни однос, заснован по основу раније оствареног приоритета при запошљавању, престао његовом кривицом или је по престанку радног односа остварио право на отпремнину, односно које је корисник права на породичну пензију.'
* čl. 1 st. 5: 'права по овом закону остварују као **допунска, уз права** која су за браниоце и чланове њихових породица утврђена … Законом о правима демобилисаних бранилаца и чланова њихових породица'.
* čl. 49 st. 1: 'Права утврђена овим законом не могу користити лица којима је остварење истих омогућено по другом правном основу.'
* FBiH Zakon o pravima demobiliziranih branilaca i članova njihovih porodica čl. 14 st. 2: cantonal bodies, public institutions and public companies 'dužni su prilikom prijema u radni odnos osigurati prednost licima iz člana 2. ovog zakona';
  st. 1: 'Nezaposlena lica'; st. 4: 'pod jednakim uslovima'.

**The reading.** St. 2 takes away 'the right of paragraph 1 of this article', the canton's own. It does not say that the person may have no priority at all, and the law calls its rights an addition beside those of the federal law it
names. The employer therefore gives the priority on the federal ground and none on the cantonal one (`both_honoured`). This is an inference from čl. 14 st. 2 with čl. 1 st. 5; no clause says 'the federal priority stays'. On the
reading not taken, that st. 2 forbids every priority, the pair would be a genuine conflict (`genuine_if_every_priority`).

Unlike BIH-2125, where the cantonal law sets the amount, conditions and procedure of the federal allowance itself, so that its condition meets the same right.
-/

namespace BihLaw.Findings.Bih4396

open BihLaw

/-- A candidate for a job, and the employer. -/
structure Candidate where
  /-- a body, public institution or public company of the canton, a city or a municipality (in both laws' lists) -/
  publicEmployer : Bool
  /-- a demobilised veteran under both laws (čl. 2 of each) -/
  veteran : Bool
  unemployed : Bool
  /-- as good a result as the other candidates (federal čl. 14 st. 4) -/
  equal : Bool
  /-- an earlier job got by priority ended by the person's fault or with severance pay, or the person draws a family pension (cantonal čl. 14 st. 2) -/
  excluded : Bool
  deriving Repr

/-- The ground on which the employer gives priority, if any. -/
structure Priority where
  federal : Bool
  cantonal : Bool
  deriving Repr

/-- Federal čl. 14 st. 1, 2, 4 (quoted above). -/
def federalPriority : Norm Candidate Priority :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima demobiliziranih branilaca i članova njihovih porodica"
        gazette := "Službene novine Federacije BiH 54/19, 29/22, 81/23, 60/24, 59/26", article := "čl. 14 st. 1, 2, 4" }
    scope := fun s => s.publicEmployer = true ∧ s.veteran = true ∧ s.unemployed = true ∧ s.equal = true
    deontic := .duty fun _ c => c.federal = true }

def cantonalSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Закон о допунским правима бранилаца и чланова њихових породица"
    gazette := "Službene novine Tuzlanskog kantona 8/26 – treći prečišćeni tekst", article := "čl. 14 st. 2" }

/-- Cantonal čl. 14 st. 2 with čl. 1 st. 5 (quoted above). Compliant: no priority under čl. 14 st. 1 of this law. -/
def cantonalBar : Norm Candidate Priority :=
  { source := cantonalSource
    scope := fun s => s.veteran = true ∧ s.unemployed = true ∧ s.excluded = true
    deontic := .duty fun _ c => c.cantonal = false }

/-- Priority on the federal ground alone honours both, for every candidate. -/
theorem both_honoured (s : Candidate) : ¬ Collide federalPriority cantonalBar s :=
  fun hc => hc.2.2 ⟨true, false⟩ ⟨rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict federalPriority cantonalBar :=
  fun ⟨s, hg⟩ => both_honoured s hg.1

/-- The reading not taken: st. 2 forbids every priority, on whatever ground. -/
def barOfEveryPriority : Norm Candidate Priority :=
  { cantonalBar with deontic := .duty fun _ c => c.cantonal = false ∧ c.federal = false }

/-- Control: on that reading a veteran who got severance pay when an earlier priority job was abolished has to be preferred and may not be. -/
theorem genuine_if_every_priority : GenuineConflict federalPriority barOfEveryPriority :=
  ⟨⟨true, true, true, true, true⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      fun _ h => Bool.noConfusion (h.1.symm.trans h.2.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih4396
