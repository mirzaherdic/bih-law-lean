import BihLaw.Defeasible

/-!
# BIH-1939: citizenship of a child born in the Federation to stateless parents: request to the service that keeps the child's birth entry, that of the residence (FBiH Zakon o državljanstvu čl. 30 st. 1, Zakon o matičnim knjigama čl. 13) vs to the service of the place of birth (rulebook 85/16 čl. 9 st. 4)

Formalized in MH-1401. FBiH citizenship law (34/16); registers law (37/12, 80/14); rulebook (85/16, 38/22, 26/25).

* Citizenship law čl. 30 st. 1: 'Lica koja žive na teritoriji Federacije zahtjev podnose matičnoj službi općine i grada koja vodi matičnu knjigu rođenih tih lica u skladu s
  propisima o matičnim knjigama.' It covers requests under čl. 5, 6 and 7; a child of stateless parents born in the Federation is one of čl. 6 st. 1.
* Registers law čl. 13 st. 1: the birth is entered where 'majka djeteta ima prijavljeno prebivalište, a ako nema prijavljeno prebivalište, … u kojima je dijete rođeno'.
  St. 3: 'Djeca stranih državljana … i izbjeglice …, kao i djeca drugih stranaca koji borave u Bosni i Hercegovini upisuju se … prema prijavljenom mjestu prebivališta, a
  ako nemaju prijavljeno prebivalište, onda prema prijavljenom mjestu boravišta, a ako nemaju prijavljeno ni boravište niti prebivalište, … prema mjestu rođenja djeteta.'
* Rulebook čl. 9 st. 4: 'Izuzetno, ako roditelji/roditelj djeteta nemaju državljanstvo ili je nepoznatog državljanstva, a dijete je rođeno na teritoriji Federacije, prijavu
  (zahtjev) za upis državljanstva u matičnu knjigu rođenih podnose roditelji/roditelj djeteta matičnoj službi općine i grada po mjestu rođenja djeteta'.

**'Izuzetno' is an exception from the rulebook's own st. 2**, which repeats čl. 13 st. 1 and 3 of the registers law. The laws have no exception for stateless parents.
The other half of st. 4, on a child that was found, does rest on one (registers law čl. 18 st. 1), and cites it.

**Which paragraph of čl. 13 covers stateless parents.** The state Zakon o strancima (88/15) čl. 6 tač. b and the Zakon o azilu čl. 2 tač. b define a stateless person as a
'stranac', so čl. 13 st. 3 ('drugih stranaca') covers their children. The registers law of 2012 names the earlier aliens law, which is not in the corpus. The conflict is
therefore proved on both readings (`Reading`): the witness's mother has a registered residence, which both paragraphs put first. For parents with only a registered stay
('boravište') it rests on st. 3 (`conflict_stay_only`, `no_collision_stay_only_general`).

**Passing the request on.** Under the ZUP čl. 65 a body without competence directs the party to the competent one or sends on what came by post. That mends a
wrong filing; it does not say which filing is right.

**Priority.** A bylaw against its law: *lex superior* names the law and does not settle. Neither text yields.
-/

namespace BihLaw.Findings.Bih1939

open BihLaw

/-- Municipalities and towns in the Federation, by number. -/
abbrev Municipality := Nat

/-- A child born (not found) in the Federation. Residences are those registered in the Federation. -/
structure Child where
  /-- the parents, or the one parent, have no citizenship -/
  parentsStateless : Bool
  livesInFederation : Bool
  birthplace : Municipality
  /-- the mother's (here also the family's) registered 'prebivalište' -/
  residence : Option Municipality
  /-- registered 'boravište' -/
  stay : Option Municipality
  deriving DecidableEq, Repr

/-- Which paragraph of registers law čl. 13 covers the children of stateless persons. -/
inductive Reading where
  /-- st. 3: a stateless person is a 'drugi stranac' -/
  | alien
  /-- st. 1: the general rule -/
  | general
  deriving DecidableEq, Repr

/-- The service that keeps the child's birth entry (registers law čl. 13 st. 1 and 3, quoted above). -/
def registerAt (r : Reading) (c : Child) : Municipality :=
  match r, c.residence, c.stay with
  | _, some m, _ => m
  | .alien, none, some m => m
  | _, none, _ => c.birthplace

def law : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article := "čl. 30 st. 1" }

def rulebook : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana",
    gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25", article := "čl. 9 st. 4" }

/-- Citizenship law čl. 30 st. 1 with registers law čl. 13 (quoted above). Conduct: the service the request is made to. The parents' citizenship is no condition of
čl. 30; the scope names stateless parents because `registerAt` is read for them only, and so does the rulebook's norm. -/
def whereRegistered (r : Reading) : Norm Child Municipality :=
  { source := law
    enacted := 20160505
    scope := fun c => c.livesInFederation = true ∧ c.parentsStateless = true
    deontic := .duty fun c m => m = registerAt r c }

/-- Rulebook čl. 9 st. 4 (quoted above). -/
def whereBorn : Norm Child Municipality :=
  { source := rulebook
    enacted := 20161029
    scope := fun c => c.parentsStateless = true
    deontic := .duty fun c m => m = c.birthplace }

theorem unsettled (r : Reading) : ¬ Settled (whereRegistered r) whereBorn ∧ ¬ Settled whereBorn (whereRegistered r) :=
  unsettled_of_rank_ne (by simp [whereRegistered, whereBorn, law, rulebook]) (fun h => h) (fun h => h)

/-- They collide whenever the register is not kept where the child was born. -/
theorem genuine_of_ne (r : Reading) (c : Child) (hl : c.livesInFederation = true) (hp : c.parentsStateless = true)
    (hne : registerAt r c ≠ c.birthplace) : GenuineConflictAt (whereRegistered r) whereBorn c := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hl, hp⟩, Norm.applies_of_no_exceptions rfl hp, ?_⟩, unsettled r⟩
  intro m ⟨h1, h2⟩
  exact hne (Eq.trans (Eq.symm h1) h2)

/-- Born in a hospital in Sarajevo (1); the family's registered residence is in Zenica (2). -/
def witness : Child := ⟨true, true, 1, some 2, none⟩

/-- The witness in words: a stateless couple with permanent leave to stay and a registered residence in Zenica has a child in a hospital in Sarajevo. The birth is entered in
Zenica, and the citizenship law sends the request for the child's citizenship there. The rulebook sends it to Sarajevo, which does not keep the entry. True on both
readings of registers law čl. 13. -/
theorem conflict : ∀ r, GenuineConflict (whereRegistered r) whereBorn := by
  intro r
  refine ⟨witness, genuine_of_ne r witness rfl rfl ?_⟩
  cases r <;> decide

/-- Parents with a registered stay only: a conflict where stateless persons are 'stranci'. -/
def stayOnly : Child := ⟨true, true, 1, none, some 2⟩

theorem conflict_stay_only : GenuineConflictAt (whereRegistered .alien) whereBorn stayOnly :=
  genuine_of_ne .alien stayOnly rfl rfl (by decide)

theorem no_collision_stay_only_general : ¬ Collide (whereRegistered .general) whereBorn stayOnly :=
  fun h => h.2.2 1 ⟨rfl, rfl⟩

/-- Control: a birth where the register is kept. -/
theorem no_collision_same_place (r : Reading) (c : Child) (h : registerAt r c = c.birthplace) :
    ¬ Collide (whereRegistered r) whereBorn c :=
  fun hc => hc.2.2 c.birthplace ⟨h.symm, rfl⟩

end BihLaw.Findings.Bih1939
