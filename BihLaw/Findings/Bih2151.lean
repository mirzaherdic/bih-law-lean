import BihLaw.Defeasible

/-!
# BIH-2151: a citizen founding a private college in Kanton Sarajevo: proof of no convictions with the application (čl. 41 st. 1) vs nobody may demand it from citizens (FBiH Zakon o krivičnom postupku čl. 227 st. 4)

Formalized in MH-1591. Cantonal act: Zakon o visokom obrazovanju (Službene novine Kantona Sarajevo 36/22, 28/25, "ZVO"). Federal acts: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP",
Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20), an unofficial consolidation in `corpus/`; Zakon o upravnom postupku ("ZUP", Službene novine Federacije BiH 2/98, 48/99, 61/22).

* ZVO čl. 41 st. 1: 'Osnivač visokoškolske ustanove podnosi zahtjev Ministarstvu … uz koji obavezno prilaže elaborat o osnivanju, dokaze o urednoj finansijskoj i
  poslovnoj istoriji, po potrebi dokaz o nekažnjavanju u skladu sa članom 40. stav (6) ovog zakona, …'
* ZVO čl. 40 st. 5: 'Osnivač visoke škole može biti domaće pravno ili fizičko lice, kao i strano pravno ili fizičko lice, …'
* ZUP čl. 67 st. 1: a body that receives an incomplete submission ('nepotpun') 'dužan je učiniti one radnje koje će osigurati da se nedostaci otklone
  i odredit će podnosiocu rok u kome je dužan da to učini'.
* ZKP čl. 227 st. 4: 'Niko nema pravo tražiti od građana da podnose dokaze o svojoj osuđivanosti, odnosno neosuđivanosti.'
* ZKP čl. 227 st. 3: 'Građanima se, na njihov zahtjev, mogu davati podaci o njihovoj osuđivanosti ili neosuđivanosti ako su im ti podaci potrebni
  radi ostvarivanja njihovih prava.'

**Whom 'Niko nema pravo tražiti od građana' binds.** Decided once for BIH-2149 to 2152: everybody, public bodies and private persons alike, also
outside criminal proceedings. The word is 'niko'. St. 1 and 2 deal with courts and state bodies and st. 3 with citizens who need the data for their
rights, so the article governs the use of the record outside the proceedings, and st. 5 makes it a special rule also against the law on access to
information. The narrow reading, a rule only for those who act in criminal proceedings (ZKP čl. 1), is **not** taken; on it nothing collides
(`no_conflict_if_only_proceedings`). What is forbidden is to *demand* that a citizen *submit* the proof ('tražiti … da podnose dokaze'). Asking for
no conviction as a condition is not touched, nor is a citizen who obtains the certificate (st. 3) and hands it in unasked.

**Shape.** What the founder 'obavezno prilaže' to the application the Ministry has the right to demand, and under ZUP čl. 67 it does so when it is missing.
The federal law gives that right to nobody. So the cantonal provision is a permission to demand, against a prohibition. The Ministry honours both by not
demanding (`both_can_be_met`); whoever encloses the proof unasked raises no question.

**'Po potrebi'.** The reference to čl. 40 st. 6, which bars natural persons convicted of listed offences, suggests that the proof is needed whenever the
founder is a natural person. The act does not say so, and the Ministry may find that it is not needed; the words are an open term, and the conflict stands
where the Ministry finds the proof needed.

**Who.** Čl. 227 st. 4 protects 'građani': natural persons. Foreigners are left out of the federal norm, the safer reading, and legal persons do not fall
under it (`no_collision_other_founders`). A natural person may found a college only, not a university.

**Priority.** Two legal orders and no clause of either act on the other.
-/

namespace BihLaw.Findings.Bih2151

inductive Founder where
  /-- a natural person, citizen -/
  | citizen
  | foreignPerson
  | legalPerson
  deriving DecidableEq, Repr

/-- An application to found a private institution of higher education. -/
structure Application where
  founder : Founder
  /-- a college ('visoka škola'), not a university -/
  college : Bool
  /-- meets the act's other conditions for its founder: for a college ten years of experience in education or research and an orderly history
  (ZVO čl. 40 st. 5), for others those of st. 2 to 4 -/
  qualified : Bool
  /-- the proof of no convictions is not enclosed -/
  proofMissing : Bool
  deriving Repr

/-- What the Ministry does about the missing proof. -/
inductive Handling where
  | demandsProof
  | doesNotDemand
  deriving DecidableEq, Repr

def zvoSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article := "čl. 41 st. 1" }

def zkpSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article := "čl. 227 st. 4" }

def whereNeeded : OpenTerm Application :=
  { term := "po potrebi"
    source := zvoSource
    decidedBy := "the Ministry that receives the application, under court review"
    why := "the act does not say when the proof is needed; it only refers to čl. 40 st. 6, on convicted natural persons" }

/-- ZVO čl. 41 st. 1 (quoted above). Conditions: a founder the act admits (natural persons for a college only) who
meets its conditions for founders (added in MH-1927); the proof is missing and is
needed (open term).
Allowed: demanding it. -/
def mayDemand : Norm Application Handling :=
  { source := zvoSource
    scope := fun s => (s.founder = .legalPerson ∨ s.college = true) ∧ s.qualified = true ∧ s.proofMissing = true ∧ whereNeeded.Holds s
    deontic := .permission fun _ h => h = .demandsProof }

/-- ZKP čl. 227 st. 4 (quoted above). Conditions: a citizen; `bindsAll` is the reading of 'niko'. Compliant: the proof is not demanded. -/
def noDemand (bindsAll : Prop) : Norm Application Handling :=
  { source := zkpSource
    scope := fun s => bindsAll ∧ s.founder = .citizen
    deontic := .duty fun _ h => h ≠ .demandsProof }

def witness : Application := { founder := .citizen, college := true, qualified := true, proofMissing := true }

/-- The witness in words: a citizen with ten years of experience in education applies to found a college and encloses everything but the proof of no
convictions. The Ministry finds it needed to check čl. 40 st. 6 and may demand it. The federal law gives nobody the right to do so. -/
theorem conflict (h : Determined [whereNeeded] witness) : GenuineConflict mayDemand (noDemand True) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl, rfl, h _ (List.mem_singleton.2 rfl)⟩, Norm.applies_of_no_exceptions rfl ⟨trivial, rfl⟩,
      .demandsProof, rfl, fun h => h rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- The Ministry can honour both by not demanding the proof. -/
theorem both_can_be_met : ∃ h : Handling, h ≠ .demandsProof := ⟨.doesNotDemand, fun h => Handling.noConfusion h⟩

/-- The reading not taken: čl. 227 st. 4 binds only those who act in criminal proceedings. -/
theorem no_conflict_if_only_proceedings : ¬ GenuineConflict mayDemand (noDemand False) :=
  fun ⟨_, h, _⟩ => h.2.1.1.1

/-- Legal persons and foreigners: the federal norm does not govern. -/
theorem no_collision_other_founders (s : Application) (h : s.founder ≠ .citizen) : ¬ Collide mayDemand (noDemand True) s :=
  fun ⟨_, hb, _⟩ => h hb.1.2

end BihLaw.Findings.Bih2151
