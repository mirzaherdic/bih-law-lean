import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2003: administrative fee for a request for a guarantee of a canton: the amount set by the canton's own act (FBiH Zakon o dugu čl. 51 st. 1, 52 st. 2, 54) vs 5.000 KM for every issuer (guarantee rulebook čl. 8 st. 1, čl. 1 st. 2)

Formalized in MH-1776.

Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 45/25):
* čl. 51 st. 1: 'Vlada Federacije donosi propis kojim se utvrđuje uspostavljanje, način finansiranja i upravljanja Garancijskim fondom, iznos i
  način naplate administrativne takse, …'
* čl. 52 st. 2: 'Administrativna taksa predstavlja iznos koji se utvrđuje propisom Vlade Federacije iz člana 51. Zakona, predstavlja bespovratnu
  naknadu za fiksne i varijabilne administrativne troškove koji se generiraju prilikom procesuiranja zahtjeva …'
* čl. 54: 'Odredbe čl. 50. do 53. na odgovarajući način primjenjuju kantoni, gradovi i općine.'
* čl. 44 lists what the minister's rulebook governs: of the money, 'način obračuna i naplate premije i provizije'. It does not name the fee.

Pravilnik o postupku izdavanja garancija (98/25) čl. 8 st. 1: 'Uz zahtjev za izdavanje garancije, tražilac garancije je dužan dostaviti dokaz o
uplati administrativne takse za obradu zahtjeva u iznosu od 5.000,00 KM.' Čl. 1 st. 2 applies it to 'sve garancije koje izdaje Federacija,
kanton, grad ili općina'.

**The reading of čl. 54** (`Reading`). `.ownAct`: applied accordingly, čl. 51 has the canton's government set the fee for the canton's guarantees.
`.federalAct`: the Federal Government's act sets it for every issuer. For the first: čl. 54 has the cantons apply čl. 51, the article on who
adopts the act; each issuer has its own fund, and the fee pays its own costs of processing. The Federal Government reads its power so: its
decision 3/26 sets the fee for 'garancije koje izdaje Federacija' only (tač. I), at 5.000 KM (tač. VI). On the second reading that amount would
hold everywhere, and it is the rulebook's (`no_conflict_federalAct`). For the Federation's own guarantees the two amounts are equal, so nothing
collides there today.

**Not modelled**: who in a city or municipality takes the Government's place; the theorem is about a canton.

**Priority**: a law against the rulebook issued under it. The law prevails, which does not settle the pair.
-/

namespace BihLaw.Findings.Bih2003

inductive Issuer where
  | federation
  | canton
  deriving Repr, DecidableEq

/-- Requests for guarantees of an issuer. -/
structure Setting where
  issuer : Issuer
  /-- The issuer's administrative costs of processing a request, in KM. -/
  costs : Nat
  /-- The amount in the act of the issuer's government, in KM. -/
  setByOwnAct : Nat
  deriving Repr

inductive Reading where
  | ownAct
  | federalAct
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/25", article := article }

def ruleSrc : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o postupku izdavanja garancija",
    gazette := "Službene novine Federacije BiH 98/25", article := "čl. 8 st. 1, čl. 1 st. 2" }

/-- Čl. 51 st. 1 with čl. 52 st. 2 and čl. 54 (quoted above). Condition encoded: the issuer is a canton. The conduct is the fee the canton's
government lays down. Allowed on `.ownAct`: a fee that pays the costs of processing; on `.federalAct` only the amount of the decision 3/26. -/
def cantonSets (r : Reading) : Norm Setting Nat :=
  { source := lawSrc "čl. 51 st. 1, čl. 52 st. 2, čl. 54"
    enacted := 20250626
    scope := fun s => s.issuer = .canton
    deontic := .permission fun s fee =>
      match r with
      | .ownAct => fee = s.costs
      | .federalAct => fee = 5000 }

/-- Čl. 8 st. 1 with čl. 1 st. 2 of the rulebook (quoted above): for every issuer the fee is 5.000 KM. -/
def fixedFee : Norm Setting Nat :=
  { source := ruleSrc
    enacted := 20251225
    scope := fun _ => True
    deontic := .duty fun _ fee => fee = 5000 }

/-- A canton whose costs of processing a request are 1.000 KM and whose government has set the fee at that amount. -/
def witness : Setting := { issuer := .canton, costs := 1000, setByOwnAct := 1000 }

/-- The law lets the canton's government set 1.000 KM; the rulebook admits only 5.000 KM. -/
theorem conflict : GenuineConflict (cantonSets .ownAct) fixedFee :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    1000, rfl, fun (h : (1000 : Nat) = 5000) => absurd h (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the other reading the amounts are the same. -/
theorem no_conflict_federalAct : ¬ GenuineConflict (cantonSets .federalAct) fixedFee :=
  fun ⟨_, ⟨_, _, _, h, hn⟩, _⟩ => hn h

/-- Čl. 52 st. 2 with čl. 54, seen from the applicant: the fee owed is the amount in the canton's act. The conduct is the fee paid. -/
def oweOwnAct : Norm Setting Nat :=
  { source := lawSrc "čl. 52 st. 2, čl. 54"
    enacted := 20250626
    scope := fun s => s.issuer = .canton
    deontic := .duty fun s fee => fee = s.setByOwnAct }

/-- Once the canton's act is adopted, the applicant owes 1.000 KM by the law and 5.000 KM by the rulebook. -/
theorem conflict_applicant : GenuineConflict oweOwnAct fixedFee :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    fun fee ⟨(h1 : fee = 1000), (h2 : fee = 5000)⟩ => by omega⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a canton that sets 5.000 KM itself meets both. -/
theorem no_collision_same_amount (s : Setting) (h : s.setByOwnAct = 5000) : ¬ Collide oweOwnAct fixedFee s :=
  fun ⟨_, _, hc⟩ => hc 5000 ⟨h.symm, rfl⟩

end BihLaw.Findings.Bih2003
