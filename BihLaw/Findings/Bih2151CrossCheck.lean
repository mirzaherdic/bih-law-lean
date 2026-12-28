import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2151, cross-check (MH-1927)

Second formalization, written without reading `BihLaw.Findings.Bih2151` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**Law.**

* Zakon o visokom obrazovanju (Službene novine Kantona Sarajevo 36/22, 28/25) čl. 41 st. 1: "Osnivač visokoškolske ustanove podnosi zahtjev Ministarstvu za
  osnivanje nove visokoškolske ustanove uz koji obavezno prilaže elaborat o osnivanju, dokaze o urednoj finansijskoj i
  poslovnoj istoriji, po potrebi dokaz o nekažnjavanju u skladu sa članom 40. stav (6) ovog zakona, …"
* Čl. 40 st. 5: "Osnivač visoke škole može biti domaće pravno ili fizičko lice, kao i strano pravno ili fizičko lice, koje
  ima minimalno 10 godina iskustva u obrazovanju i/ili istraživanju te urednu finansijsku i poslovnu istoriju u
  posljednjih deset godina rada."
* Čl. 40 st. 6: a natural person sentenced to prison by a final judgment for the listed offences cannot found a college.
* Zakon o krivičnom postupku Federacije Bosne i Hercegovine (35/03 … 74/20) čl. 227 st. 4: "Niko nema pravo tražiti od
  građana da podnose dokaze o svojoj osuđivanosti, odnosno neosuđivanosti." St. 3 lets citizens have data on their
  convictions "na njihov zahtjev … ako su im ti podaci potrebni radi ostvarivanja njihovih prava"; st. 1 and 2 say which
  bodies may get the data themselves. No paragraph has an exception 'osim ako'.

*Readings.*

* "Po potrebi … u skladu sa članom 40. stav (6)": the proof is not asked for in every application. St. 6 speaks of natural
  persons, so the words may mean no more than 'when the founder is a natural person'; they may also leave it to the
  Ministry. `conflict` takes the second reading, with "po potrebi" as an open term and its determination as a
  hypothesis; `conflict_if_needed_means_natural_person` proves the conflict without it on the first.
* The founder's duty to enclose is the Ministry's power to demand: it receives the application (st. 1) and an application
  without the paper is not complete. The norm is therefore a permission of the Ministry, and its conduct is the demand.
* "Niko" has no limit to criminal proceedings, and st. 2 and 3 of čl. 227 speak of matters outside them. Čl. 1 of the law
  says that it lays down the rules by which courts, prosecutors and parties act in criminal matters:
  `no_collision_if_only_criminal_proceedings` is the reading that removes the conflict.
* "Građani" is taken in its narrowest sense, natural persons who are citizens of BiH, so the witness is one.
* A demand for a legal person's papers does not fall under čl. 227 st. 4 (`no_collision_for_legal_person`).
* The two laws are of different legal orders and neither names the other: no rule of priority settles the pair. That the
  cantonal law is later and special for founders decides nothing across the orders.
-/

namespace BihLaw.Findings.Bih2151CrossCheck

open BihLaw

/-- Who founds the institution. -/
inductive Founder where
  | natural | legal | canton
  deriving Repr, DecidableEq

/-- An application is before the Ministry, or a body asks a person for a paper in another matter. -/
structure Situation where
  /-- an application to the Ministry of Kanton Sarajevo to found a new higher education institution (čl. 41 st. 1) -/
  foundingApplication : Bool
  /-- the institution is a "visoka škola" (otherwise a university) -/
  college : Bool
  founder : Founder
  /-- the person asked is a citizen of BiH (a natural person) -/
  citizen : Bool
  /-- years of experience in education or research -/
  yearsExperience : Nat
  /-- orderly financial and business history in the last ten years -/
  orderlyHistory : Bool
  /-- a school, institution or foreign university that meets the conditions for founders in st. 2 to 4 -/
  institutionalFounder : Bool
  /-- the paper is asked for in criminal proceedings -/
  criminalProceedings : Bool
  deriving Repr, DecidableEq

/-- What the body does: whether it demands proof that the person has, or has not, been convicted. -/
structure Conduct where
  demandsProof : Bool
  deriving Repr, DecidableEq

/-- The application is one of a founder the law admits: for a college a natural or legal person with ten years of
experience and an orderly history (st. 5), or an institution of st. 2 to 4. The canton founds public institutions by its
own act (st. 1) and applies to nobody. The conviction of st. 6 is what the proof is to show, not a condition of the duty. -/
def Application (s : Situation) : Prop :=
  s.foundingApplication = true ∧ s.founder ≠ .canton ∧
    ((s.college = true ∧ 10 ≤ s.yearsExperience ∧ s.orderlyHistory = true) ∨
      (s.founder = .legal ∧ s.institutionalFounder = true))

/-- "Po potrebi": when the proof is needed is for the Ministry that receives the application to say. -/
def poPotrebi : OpenTerm Situation :=
  { term := "po potrebi"
    source := { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju", gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article := "čl. 41 st. 1" }
    decidedBy := "Ministarstvo nadležno za visoko obrazovanje Kantona Sarajevo (čl. 41 st. 1 and 2)"
    why := "The law does not say in which applications the proof is needed; it only refers to čl. 40 st. 6." }

/-- čl. 41 st. 1: the founder "obavezno prilaže … po potrebi dokaz o nekažnjavanju": the Ministry may demand it. In force
eight days after publication. -/
def mayDemand : Norm Situation Conduct :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju", gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article := "čl. 41 st. 1" }
    enacted := 20220916
    scope := fun s => Application s ∧ poPotrebi.Holds s
    deontic := .permission fun _ c => c.demandsProof = true }

def zkp : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, \
      9/09, 12/10, 8/13, 59/14, 74/20",
    article := "čl. 227 st. 4" }

/-- Čl. 227 st. 4: nobody may demand from citizens proof of their convictions or of having none. -/
def noDemand : Norm Situation Conduct :=
  { source := zkp
    enacted := 20030801
    scope := fun s => s.founder = .natural ∧ s.citizen = true
    deontic := .duty fun _ c => c.demandsProof = false }

/-- A citizen of BiH with twelve years of experience in education and an orderly history applies to found a college. -/
def witness : Situation :=
  { foundingApplication := true, college := true, founder := .natural, citizen := true, yearsExperience := 12,
    orderlyHistory := true, institutionalFounder := false, criminalProceedings := false }

theorem witness_applies : Application witness :=
  ⟨rfl, by decide, Or.inl ⟨rfl, by decide, rfl⟩⟩

/-- **The conflict.** A citizen applies to found a private college. Where the Ministry finds the proof needed, the cantonal law lets it
demand proof of no convictions with the application; the Federation's law says nobody may demand that from a citizen. -/
theorem conflict (h : Determined [poPotrebi] witness) : GenuineConflict mayDemand noDemand := by
  refine ⟨witness, ⟨⟨⟨witness_applies, h _ (List.mem_singleton.mpr rfl)⟩, by intro e he; cases he⟩,
    ⟨⟨rfl, rfl⟩, by intro e he; cases he⟩, ⟨true⟩, rfl, by simp [noDemand]⟩, ?_⟩
  exact unsettled_of_order_ne (by simp [mayDemand, noDemand, zkp]) (fun h => h) (fun h => h)

/-- The first reading of "po potrebi": the proof is needed when the founder is a natural person. -/
def mayDemandNatural : Norm Situation Conduct :=
  { mayDemand with scope := fun s => Application s ∧ s.founder = .natural }

/-- On that reading the conflict needs no determination. -/
theorem conflict_if_needed_means_natural_person : GenuineConflict mayDemandNatural noDemand := by
  refine ⟨witness, ⟨⟨⟨witness_applies, rfl⟩, by intro e he; cases he⟩, ⟨⟨rfl, rfl⟩, by intro e he; cases he⟩,
    ⟨true⟩, rfl, by simp [noDemand]⟩, ?_⟩
  exact unsettled_of_order_ne (by simp [mayDemandNatural, mayDemand, noDemand, zkp]) (fun h => h) (fun h => h)

/-- Control: a legal person's application meets no ban. -/
theorem no_collision_for_legal_person (s : Situation) (h : s.founder = .legal) : ¬ Collide mayDemand noDemand s := by
  intro hc
  have := hc.2.1.1.1
  rw [h] at this
  cases this

/-- The ban read as a rule for criminal proceedings only. -/
def noDemandCriminal : Norm Situation Conduct :=
  { noDemand with scope := fun s => noDemand.scope s ∧ s.criminalProceedings = true }

/-- Control: on that reading an application outside criminal proceedings meets no ban. -/
theorem no_collision_if_only_criminal_proceedings (s : Situation) (h : s.criminalProceedings = false) :
    ¬ Collide mayDemand noDemandCriminal s := by
  intro hc
  have := hc.2.1.1.2
  rw [h] at this
  cases this

end BihLaw.Findings.Bih2151CrossCheck
