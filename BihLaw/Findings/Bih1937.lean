import BihLaw.Defeasible

/-!
# BIH-1937: citizenship of a deceased person established on request for anyone not entered (FBiH Zakon o državljanstvu čl. 31 st. 1) vs only for one who died in the Federation after 5. 5. 2016 with a last residence there (rulebook 85/16 čl. 54 st. 2, 4, 5 and 7)

Formalized in MH-1401. FBiH citizenship law ("law", 34/16); rulebook (85/16, 38/22, 26/25).

* Law čl. 31 st. 1: 'Zahtjev za utvrđivanje državljanstva Federacije može se podnijeti za umrlo lice čije državljanstvo nije upisano u matičnu knjigu rođenih ili knjigu
  državljana ako ta činjenica predstavlja osnov za ostvarivanje nekog nasljednog ili drugog prava zasnovanog na zakonu za srodnike umrlog lica ili drugo lice koje ima
  neposredan pravni interes zasnovan na zakonu, što se bliže uređuje propisom iz člana 48. ovog zakona.' St. 2: the request goes to the service 'koja vodi matičnu knjigu
  rođenih umrlog lica', so the birth is in a register in the Federation.
* Rulebook čl. 54 st. 2: 'Odredba člana 31. Zakona … odnosi se na lice koje je rođeno na teritoriji Federacije … i umrlo nakon stupanja na snagu Zakona (5.5.2016.
  godine) na teritoriji Federacije …, koje je imalo posljednje prijavljeno prebivalište u Federaciji …, a kojem je propušteno da se upiše činjenica državljanstva'.
* St. 4 tač. c asks for an extract or certificate 'kao dokaz da je lice umrlo u Federaciji nakon 5.5.2016. godine'. By st. 5 the request is granted or refused depending on
  the conditions of čl. 31 and the proofs; by st. 7 it is refused (čl. 44) if the conditions of čl. 31, as st. 2 reads them, are not met.

**May the rulebook narrow the law?** 'Bliže uređuje' and čl. 48 leave it the procedure, the evidence and the manner of entry. The Zakon o organizaciji organa uprave u
FBiH (35/05) lets a ministry make bylaws only 'u granicama ovlaštenja' (čl. 67 st. 1), and a rulebook 'bliže razrađuje' the provisions of a law 'radi osiguranja uvjeta
za odgovarajuću primjenu tog zakona' (čl. 68 st. 1). To take out persons the law covers is neither. The place of death says nothing about whether someone was a citizen.

**The date.** That the law does not reach deaths before it entered into force could be argued. The witness does not depend on it: the person died in 2020, was born in the
Federation and had the last residence there. Only the place of death is missing.

**Other means of proof.** Law čl. 43 st. 4 helps where data cannot be had. Here the death abroad is documented; what is missing is a death in the Federation.

**Model.** The permission is to have the citizenship established on request; that the deceased was in fact a citizen (`wasCitizen`) is a condition in it, so
that no more is claimed than an outcome on the merits.

**Priority.** A bylaw against its law: *lex superior* names the law and does not settle. Neither text yields: 'što se bliže uređuje' calls for detail, it does not
give way.
-/

namespace BihLaw.Findings.Bih1937

open BihLaw

/-- A request to establish the Federation's citizenship of a deceased person. -/
structure Request where
  /-- the birth is entered in a register in the Federation (law čl. 31 st. 2) -/
  birthInFbihRegister : Bool
  /-- the citizenship is entered in the register of births or the book of citizens -/
  citizenshipEntered : Bool
  /-- a right founded on law of a relative, or of another with a direct legal interest, depends on it -/
  legalInterest : Bool
  /-- the deceased met the conditions of citizenship -/
  wasCitizen : Bool
  bornInFederation : Bool
  /-- died after 5. 5. 2016 -/
  diedAfterLaw : Bool
  diedInFederation : Bool
  lastResidenceInFederation : Bool
  deriving DecidableEq, Repr

inductive Decision where
  | establish
  | refuse
  deriving DecidableEq, Repr

def law : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article := "čl. 31 st. 1" }

def rulebook : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana",
    gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25", article := "čl. 54 st. 2" }

/-- Law čl. 31 st. 1 and 2 (quoted above): for a deceased person whose citizenship was not entered the request may be made, and the citizenship established. -/
def anyDeceased : Norm Request Decision :=
  { source := law
    enacted := 20160505
    scope := fun r => r.birthInFbihRegister = true ∧ r.citizenshipEntered = false ∧ r.legalInterest = true ∧ r.wasCitizen = true
    deontic := .permission fun _ d => d = .establish }

/-- The persons to whom rulebook čl. 54 st. 2 confines čl. 31 of the law. -/
def Confined (r : Request) : Prop :=
  r.bornInFederation = true ∧ r.diedAfterLaw = true ∧ r.diedInFederation = true ∧ r.lastResidenceInFederation = true

/-- Rulebook čl. 54 st. 2, 4, 5 and 7 (quoted above): a request under čl. 31 is refused for a person outside st. 2. -/
def onlyDeathsInFederation : Norm Request Decision :=
  { source := rulebook
    enacted := 20161029
    scope := fun r => r.citizenshipEntered = false
    deontic := .duty fun r d => ¬ Confined r → d = .refuse }

/-- Born in Sarajevo and entered there, last residence in Sarajevo, died in Vienna in 2020. -/
def witness : Request := ⟨true, false, true, true, true, true, false, true⟩

/-- The witness in words: a woman born in Sarajevo, whose citizenship was never entered, lived in Sarajevo and died in a hospital in Vienna in 2020. Her son needs her
citizenship established for an inheritance. The law lets him have it established; the rulebook has the request refused because she did not die in the Federation. -/
theorem conflict : GenuineConflict anyDeceased onlyDeathsInFederation := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    .establish, rfl, ?_⟩,
    unsettled_of_rank_ne (by simp [anyDeceased, onlyDeathsInFederation, law, rulebook]) (fun h => h) (fun h => h)⟩
  intro h
  exact Decision.noConfusion (h (fun hc => Bool.noConfusion hc.2.2.1))

/-- Control: for the persons of čl. 54 st. 2 nothing collides. -/
theorem no_collision_confined (r : Request) (h : Confined r) : ¬ Collide anyDeceased onlyDeathsInFederation r := by
  intro ⟨_, _, d, _, hd⟩
  exact hd fun hn => absurd h hn

end BihLaw.Findings.Bih1937
