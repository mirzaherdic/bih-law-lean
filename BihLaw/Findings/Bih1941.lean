import BihLaw.Defeasible

/-!
# BIH-1941: later entry of a child's citizenship without the parents' certificates: the party must enclose them (FBiH citizenship rulebook čl. 15 st. 1 with čl. 52), and the registry must obtain register data itself (FBiH Zakon o matičnim knjigama čl. 6 st. 2)

Formalized in MH-1402, decided as its parallels BIH-1740 and BIH-1837. A ministry's rulebook against a law: Pravilnik o postupku, dokaznim
sredstvima i načinu upisa državljanstva … (Službene novine Federacije BiH 85/16, in force 29. 10. 2016; 38/22 and 26/25 did not change čl. 15 or 52)
and Zakon o matičnim knjigama (ZMK; 37/12, in force 11. 5. 2012; 80/14 did not change čl. 6).

* Rulebook čl. 52: 'Uz zahtjev za naknadni upis činjenice državljanstva Federacije u matičnu knjigu rođenih, za lica koja državljanstvo
  Federacije stiču po osnovu čl.: 5., 6. i 7. Zakona, stranka je dužna priložiti odgovarajuću dokumentaciju utvrđenu u članu 15. i čl. 17. do 20.
  ovog pravilnika …'. Čl. 15 st. 1: 'Za sticanje državljanstva Federacije na osnovu člana 5. stav (1) Zakona (po osnovu porijekla), podnosilac
  prijave odnosno zahtjeva … dužan je uz prijavu odnosno zahtjev priložiti …'; every one of its points a) to f) asks for the 'uvjerenje o
  državljanstvu Federacije' of a parent.
* ZMK čl. 6 st. 2: 'Kada organ uprave općine i grada nadležan za matične knjige ili organi unutrašnjih poslova kantona i Federacije rješavaju po
  zahtjevu građana radi utvrđivanja činjenica i podataka koji se vode u matičnim knjigama (redovan ili naknadni upis), dužni su dokaz o tim
  činjenicama ili podacima pribaviti po službenoj dužnosti od organa uprave općine i grada koji vodi matične knjige o tim podacima …'

The parent's certificate is drawn from the registers: 'Nadležni matičar izdaje uvjerenje o državljanstvu Federacije na osnovu podataka upisanih u
matičnu knjigu rođenih, odnosno u matičnu knjigu državljana' (ZMK čl. 63 st. 6). The municipal service decides on the later entry (rulebook čl. 51
st. 2, 53 st. 1).

**What this rests on.** 'Pribaviti po službenoj dužnosti' takes the burden of the proof off the citizen. The FBiH instruction on keeping the
registers reads it so (51/13, tač. 26 st. 2: where 'stranka nije … pribavila izvod ili uvjerenje', the registrar obtains the proof). If the body may
obtain the proof and still demand it, nothing collides (`apart_if_both_may_be_done`).

**Priority.** The ranks differ, so neither *lex specialis* nor *lex posterior* reaches the pair. Zakon o državljanstvu Federacije čl. 35 lets
the bylaws issued under it depart from the Zakon o upravnom postupku; it does not name the ZMK, so no clause makes ZMK čl. 6 st. 2 give way.
The law is to be applied (`law_prevails`).

Modelling choices. A situation is a request without the parent's certificate in the file; the conduct is what the deciding body does about it.
-/

namespace BihLaw.Findings.Bih1941

open BihLaw

/-- Who decides on the request. -/
inductive Decider where
  /-- 'organ uprave općine i grada nadležan za matične knjige' -/
  | registry
  /-- 'organi unutrašnjih poslova kantona i Federacije' -/
  | interior
  | otherBody
  deriving DecidableEq, Repr

/-- The ground on which the citizenship of the Federation is claimed. -/
inductive Ground where
  /-- Zakon o državljanstvu Federacije čl. 5 st. 1 -/
  | descent
  | otherGround
  deriving DecidableEq, Repr

/-- A citizen's request, with no certificate of the parent's citizenship in the file. -/
structure Request where
  decider : Decider
  /-- facts are to be established for an entry in the registers, regular or later -/
  forEntry : Bool
  ground : Ground
  /-- the parent's citizenship is entered in a register kept by a municipality or city in the Federation -/
  federationRegister : Bool
  deriving Repr

/-- What the body does about the missing proof. -/
structure Handling where
  /-- requires the party to supply the certificate -/
  requiresOfParty : Bool
  /-- obtains the proof itself from the body that keeps the register -/
  obtainsItself : Bool
  deriving Repr

/-- Rulebook čl. 15 st. 1 with čl. 52 (quoted above). Conditions encoded: a report or request for entry, on the ground of descent. Compliant:
the certificate is required of the party. -/
def enclosure : Norm Request Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana",
        gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25", article := "čl. 15 st. 1" }
    enacted := 20161029
    scope := fun r => r.forEntry = true ∧ r.ground = .descent
    deontic := .duty fun _ h => h.requiresOfParty = true }

/-- ZMK čl. 6 st. 2 (quoted above). Conditions encoded: the registry or an interior authority decides on a citizen's request; the facts are
established for a regular or later entry; the data are in a register kept by a municipality or city in the Federation. Compliant: the body
obtains the proof itself and does not put it on the party. -/
def exOfficio : Norm Request Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
        gazette := "Službene novine Federacije BiH 37/12, 80/14", article := "čl. 6 st. 2" }
    enacted := 20120511
    scope := fun r => r.decider ≠ .otherBody ∧ r.forEntry = true ∧ r.federationRegister = true
    deontic := .duty fun _ h => h.obtainsItself = true ∧ h.requiresOfParty = false }

/-- Later entry of a child's citizenship in Tuzla; the father's citizenship is entered in Mostar. -/
def witness : Request := { decider := .registry, forEntry := true, ground := .descent, federationRegister := true }

theorem collide : Collide enclosure exOfficio witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨fun h => Decider.noConfusion h, rfl, rfl⟩,
    fun _ h => Bool.noConfusion (h.2.2.symm.trans h.1)⟩

/-- The witness in words: parents in Tuzla ask for the later entry of their child's citizenship of the Federation and do not enclose the
certificate of the father's citizenship, which is entered in Mostar. The rulebook makes the party enclose it; the law makes the registry that
decides obtain the proof from Mostar itself. It cannot both require the certificate of the party and take the proof on itself. A bylaw against a
law is not settled by any reconciling rule. -/
theorem conflict : GenuineConflict enclosure exOfficio :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- *Lex superior*: the law is the norm to apply. -/
theorem law_prevails : Prevails exOfficio enclosure witness :=
  (superior_beats_posterior (a := exOfficio) (b := enclosure) rfl (by unfold Rank.Above; decide) (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- ZMK čl. 6 st. 2 under a reading **not** taken: the body obtains the proof, whatever it asks of the party besides. -/
def exOfficioBeside : Norm Request Handling :=
  { exOfficio with deontic := .duty fun _ h => h.obtainsItself = true }

theorem apart_if_both_may_be_done (r : Request) : ¬ Collide enclosure exOfficioBeside r :=
  fun ⟨_, _, h⟩ => h { requiresOfParty := true, obtainsItself := true } ⟨rfl, rfl⟩

/-- Control: for a parent entered in Republika Srpska or abroad the law says nothing, and the party encloses the certificate. -/
theorem apart_without_register (r : Request) (h : r.federationRegister = false) : ¬ Collide enclosure exOfficio r :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2.2)

end BihLaw.Findings.Bih1941
