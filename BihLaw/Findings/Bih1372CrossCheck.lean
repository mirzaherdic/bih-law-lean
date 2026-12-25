import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1372, cross-check (MH-1327): sanction for an employee who leaves work without approval

Second formalization, written without reading `BihLaw.Findings.Bih1372` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the articles in `corpus/`.

* Posavina čl. 50 st. 2 tač. a: "Lake povrede službene dužnosti su: … 2) napuštanje posla tijekom radnog vremena bez odobrenja ili
  iz neopravdanih razloga", extended to employees by čl. 72 ("stegovnu odgovornost … primjenjuju se i na namještenike"). Čl. 51
  tač. a: "za lake povrede službene dužnosti izriču se stegovne mjere: 1) usmena opomena, 2) javna pismena opomena, 3) novčana
  kazna do 10% od mjesečne plaće državnog službenika za period do tri mjeseca". (Čl. 51 cites "članka 51." for the breaches; it
  means čl. 50, the only article that lists them.)
* FBiH čl. 53 st. 2: "Lahke povrede službene dužnosti su: … 2) napuštanje posla u toku radnog vremena bez odobrenja, ili iz
  neopravdanih razloga". Čl. 54 st. 1 tač. 1: "za lahke povrede službene dužnosti izriču se disciplinske mjere: - opomena, - javna
  opomena". A fine ("novčana kazna") stands only in tač. 2, for severe breaches.

The breach has two alternatives in both laws, in the same words. The claim is about the first, a fact; the second ("iz
neopravdanih razloga", an open term) is left out of the situation type, so of both norms alike.

FBiH čl. 52 (liability for breaches "utvrđene ovim ili drugim zakonom") is about which acts are breaches, not about the measures,
which čl. 54 lists for the breaches of čl. 53. Čl. 53 st. 3 with Zakon o državnoj službi čl. 55 st. 2 tač. i ("kršenje pravila radne
discipline") does not make this act severe: čl. 53 st. 2 tač. 2 names it, in the same act, as a light breach.

Priority: the norms are of different legal orders and neither gives way to the other (Posavina čl. 72 "ako ovim
Zakonom nije drugačije propisano" speaks of its own articles only; the special laws of Posavina čl. 81 and FBiH čl. 73
concern other services), so nothing settles the collision (`unsettled_of_order_ne`). FBiH čl. 79 told the cantons to
repeal their laws on employees ("staviti van snage svoje zakone kojima su uređeni radni odnosi namještenika u
kantonalnim, općinskim i gradskim organima državne službe"); it is no clause on which of two norms to apply.
-/

namespace BihLaw.Findings.Bih1372CrossCheck

open BihLaw

/-- Where the employee works. Posavina čl. 1 st. 2: "Pod tijelima državne službe … podrazumjevaju se županijska i
općinska tijela uprave." FBiH čl. 1: "u organima državne uprave Federacije Bosne i Hercegovine …, kantona, grada i
općina". The services to which both laws apply only correspondingly (Posavina čl. 81, FBiH čl. 73) are left out of
the type, so of both norms alike. -/
inductive Body where
  | posavinaCanton
  | posavinaMunicipality
  | elsewhereInFederation
  deriving Repr, DecidableEq

/-- Posavina čl. 1 st. 1 and 3 and 4, čl. 6 st. 4 ("Ovaj Zakon se ne primjenjuje na policijske službenike
Županije."); FBiH čl. 3 ("Namještenici su osobe koje u organima državne službe obavljaju poslove utvrđene u popisu
iz člana 6. ovog Zakona."). -/
inductive Status where
  | employee
  | civilServant
  | police
  deriving Repr, DecidableEq

/-- An administrative body of the canton or of one of its municipalities. -/
def Body.inPosavina : Body → Bool
  | .elsewhereInFederation => false
  | _ => true

def posavinaSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- The disciplinary measures and penalties the two laws name. Posavina's "usmena opomena" and "javna pismena opomena"
are read as the federal law's "opomena" and "javna opomena": both laws have a plain and a public warning.
`payCut percent months`: a fine of so many per cent of the monthly pay for so many months. -/
inductive Sanction where
  | warning
  | publicWarning
  | payCut (percent months : Nat)
  | competitionBan (months : Nat)
  | raiseSuspension (months : Nat)
  | dismissal
  deriving Repr, DecidableEq

/-- A person leaves work during working hours. `approved`: with approval. `culpable`: by their fault (Posavina čl. 50
st. 1, "nastalih kao rezultat njegove krivice"). -/
structure Leaving where
  body : Body
  status : Status
  approved : Bool
  culpable : Bool
  deriving Repr, DecidableEq

/-- Posavina čl. 50 st. 2 tač. a) 2), 51 tač. a and 72 (quoted above): the three measures that may be imposed. -/
def posavina : Norm Leaving Sanction :=
  { source := posavinaSrc "čl. 51", enacted := 20131128,
    scope := fun l => l.body.inPosavina = true ∧ (l.status = .employee ∨ l.status = .civilServant) ∧
      l.approved = false ∧ l.culpable = true,
    deontic := .permission fun _ x =>
      x = .warning ∨ x = .publicWarning ∨ ∃ p m, x = .payCut p m ∧ p ≤ 10 ∧ m ≤ 3 }

/-- FBiH čl. 53 st. 2 tač. 2 and 54 st. 1 tač. 1 with čl. 1 and 3 (quoted above): a sanction imposed for this breach is one
of the two warnings. -/
def fbih : Norm Leaving Sanction :=
  { source := fbihSrc "čl. 54 st. 1 tač. 1", enacted := 20050816,
    scope := fun l => l.status = .employee ∧ l.approved = false,
    deontic := .duty fun _ x => x = .warning ∨ x = .publicWarning }

/-- An employee of a cantonal administrative body leaves work during working hours, by their own fault, without approval. -/
def witness : Leaving :=
  { body := .posavinaCanton, status := .employee, approved := false, culpable := true }

/-- For the witness Posavina's law allows a fine of 10 % of the monthly pay for three months; the federal law allows
only a warning or a public warning for the same light breach. -/
theorem conflict : GenuineConflict posavina fbih :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .payCut 10 3, Or.inr (Or.inr ⟨10, 3, rfl, by decide, by decide⟩), by simp⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1372CrossCheck
