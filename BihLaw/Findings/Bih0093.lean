import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0093: order to sell shares acquired without consent: an appeal against an Agency act suspends it (Zakon o Agenciji FBiH čl. 12 st. 4) vs the acquirer loses all rights from the shares from receipt of the order (ZoB čl. 37 st. 4, 5): rejected

Zakon o bankama (Službene novine Federacije BiH 27/17, with 22/25 and 59/26 applied in corpus/; čl. 37
unchanged by both) and Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine (Službene novine
Federacije BiH 75/17). Examined in MH-338.

The texts. ZoB čl. 37: the Agency 'će rješenjem naložiti tom licu da proda dionice koje je steklo bez
saglasnosti i dostavi dokaz o prodaji' (st. 1), with a term for the sale of three to nine months (st. 2);
'Od prijema rješenja iz stava (1) ovog člana sticalac ne može ostvarivati nikakva prava ni iz jedne dionice
za koju je naložena prodaja, a kvorum za glasanje i potrebna većina … računaju se u odnosu na ukupan broj
dionica sa pravom glasa umanjen za iznos dionica kojima je oduzeto pravo glasa' (st. 4); the bank must
'obezbijedi[ti] da sticalac … ne ostvaruje nikakva prava ni iz jedne dionice za koju je dat nalog za prodaju'
and report monthly 'od prijema rješenja … do isteka određenog roka za prodaju dionica' (st. 5); 'Izuzetno od
stava (4)', the Agency may appoint a voting delegate (st. 6), whose mandate 'traje do dana prodaje dionica'
(st. 9). Zakon o Agenciji čl. 12: appeal within 15 days (st. 2), eight days against the acts listed in st. 3
(a sale order is not among them); 'Žalba na akt Agencije ima odloženo dejstvo, osim u slučajevima iz stava
(3) ovog člana kao i u svim drugim slučajevima gdje bi odlaganje izvršenja rješenja moglo imati posljedice na
finansijsku stabilnost u kojim žalba ne odlaže izvršenje rješenja' (st. 4); 'Slučajevi u kojima žalba ne
odlaže izvršenje rješenja odnose se na …' (st. 5).

Why rejected.
* Čl. 12 st. 4–5 of the Zakon o Agenciji say what the suspensive effect is: its exceptions are the cases
  where 'odlaganje izvršenja rješenja' could harm financial stability, 'u kojim žalba ne odlaže izvršenje
  rješenja'. An appeal postpones the **execution** of the act: what the act orders. A sale order orders the
  acquirer to sell and to deliver proof of the sale (ZoB čl. 37 st. 1); pending the appeal the sale cannot be
  enforced and the term for it does not run against him.
* The loss of rights is not something the order orders. ZoB čl. 37 st. 4 attaches it by law to the
  **receipt** of the order ('Od prijema rješenja'), not to its finality or enforceability, and the rest of the
  article is built on that interim regime running from receipt until the sale: the bank's monthly reports
  from receipt to the end of the term (st. 5 tač. b), the voting delegate 'izuzetno od stava (4)' whose
  mandate lasts until the sale (st. 6, 9). So the appeal and the loss of rights govern different things:
  pending the appeal nobody enforces the sale, and the acquirer exercises no rights. Both are honoured
  (`compatible`).
* The finding's reading, that 'odloženo dejstvo' also suspends the statutory effects tied to the act,
  makes them collide (`collides_if_suspends_effects`). Even then the framework settles it: the two laws are of
  one legal order and rank, the Zakon o Agenciji is the later act (in force 12 October 2017; the ZoB on
  20 April 2017), and the conditions cross (čl. 37 st. 4 governs from receipt whether or not an appeal is
  lodged, čl. 12 st. 4 every appealed act of the Agency), so *lex posterior* decides for the Zakon o Agenciji
  and nothing points back (`settled_if_suspends_effects`). ZoB čl. 6 st. 2 ('Postupak po žalbi provodi se u
  skladu sa propisom kojim se reguliše rad Agencije') points the same way. On neither reading is there a
  genuine conflict.
-/

namespace BihLaw.Findings.Bih0093

/-- An acquirer of a qualifying holding in a bank in the Federation without the Agency's consent, on a
given day. -/
structure Case where
  /-- The acquirer has received the Agency's order to sell the shares (ZoB čl. 37 st. 1, 4). -/
  saleOrderReceived : Bool
  /-- An appeal against the Agency's act is pending (Zakon o Agenciji čl. 12 st. 2). -/
  appealPending : Bool
  /-- The act is one of those listed in Zakon o Agenciji čl. 12 st. 3 (withdrawal of the licence,
  appointment of administrators, dismissal of board members, resolution tools). A sale order is not. -/
  listedInSt3 : Bool
  deriving Repr

/-- Conduct that day: whether the sale is enforced against the acquirer (or the term for it runs against
him), and whether the acquirer exercises rights from the shares (votes, dividends). -/
structure Conduct where
  saleEnforced : Bool
  rightsExercised : Bool
  deriving Repr

def zobSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

def agencySource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 75/17", article }

/-- Zakon o Agenciji čl. 12 st. 4: the exception to the suspensive effect. -/
def financialStability : OpenTerm Case :=
  { term := "gdje bi odlaganje izvršenja rješenja moglo imati posljedice na finansijsku stabilnost"
    source := agencySource "čl. 12 st. 4"
    decidedBy := "Agencija za bankarstvo FBiH, on appeal its second-instance commission (čl. 13)"
    why := "an assessment of possible consequences; st. 5 only says such cases concern urgent measures and harm that cannot be prevented otherwise" }

/-- The conditions of the suspensive effect: an appeal pending against an act not listed in st. 3, and no
finding that delay could affect financial stability. -/
def suspensionScope (s : Case) : Prop :=
  s.appealPending = true ∧ s.listedInSt3 = false ∧ ¬ financialStability.Holds s

/-- ZoB čl. 37 st. 4: "Od prijema rješenja iz stava (1) ovog člana sticalac ne može ostvarivati nikakva
prava ni iz jedne dionice za koju je naložena prodaja"; st. 5 tač. a: the bank must "obezbijedi[ti] da
sticalac … ne ostvaruje nikakva prava".

Conditions encoded: the order has been received. Compliant: no rights exercised. In force 20 April 2017
(27/17 of 12 April 2017, eighth day, čl. 254). -/
def noRights : Norm Case Conduct :=
  { source := zobSource "čl. 37 st. 4, st. 5 tač. a"
    enacted := 20170420
    scope := fun s => s.saleOrderReceived = true
    deontic := .duty fun _ c => c.rightsExercised = false }

/-- Zakon o Agenciji čl. 12 st. 4, as read here: "Žalba na akt Agencije ima odloženo dejstvo, osim u
slučajevima iz stava (3) ovog člana kao i u svim drugim slučajevima gdje bi odlaganje izvršenja rješenja
moglo imati posljedice na finansijsku stabilnost u kojim žalba ne odlaže izvršenje rješenja."

Conditions encoded: `suspensionScope`. Compliant: the act is not executed (the sale is not enforced). In
force 12 October 2017 (75/17 of 4 October 2017, eighth day, čl. 54). -/
def suspension : Norm Case Conduct :=
  { source := agencySource "čl. 12 st. 4"
    enacted := 20171012
    scope := suspensionScope
    deontic := .duty fun _ c => c.saleEnforced = false }

/-- Why rejected: pending the appeal nobody enforces the sale and the acquirer exercises no rights; both
norms are honoured in every situation. -/
theorem compatible (s : Case) : ¬ Collide suspension noRights s := by
  intro ⟨_, _, h⟩
  exact h ⟨false, false⟩ ⟨rfl, rfl⟩

/-- The reading not taken: the suspensive effect also suspends the statutory effects tied to the act, so the
appellant keeps his rights from the shares while the appeal is pending. -/
def suspendsEffects : Norm Case Conduct :=
  { source := agencySource "čl. 12 st. 4"
    enacted := 20171012
    scope := suspensionScope
    deontic := .permission fun _ c => c.saleEnforced = false }

/-- The finding's case: the order received on 1 March, appealed within 15 days, a general meeting on
20 March. -/
def appealedOrder : Case := { saleOrderReceived := true, appealPending := true, listedInSt3 := false }

/-- On that reading the acquirer may vote at the meeting while the bank must keep him from voting. -/
theorem collides_if_suspends_effects (h : ¬ financialStability.Holds appealedOrder) :
    Collide suspendsEffects noRights appealedOrder :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h⟩, Norm.applies_of_no_exceptions rfl rfl,
    ⟨⟨false, true⟩, rfl, fun e => Bool.noConfusion e⟩⟩

/-- A received order not appealed: čl. 37 st. 4 governs it, čl. 12 st. 4 does not. -/
def unappealedOrder : Case := { saleOrderReceived := true, appealPending := false, listedInSt3 := false }

/-- Even on that reading the collision is settled: same legal order and rank, the Zakon o Agenciji is the
later act, and the ZoB norm is not narrower (it also governs an unappealed order), so nothing points back. -/
theorem settled_if_suspends_effects : Settled suspendsEffects noRights := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h := hp.2.2.1 unappealedOrder rfl
    exact Bool.noConfusion h.1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- So on neither reading is there a genuine conflict at the finding's case. -/
theorem not_genuine_if_suspends_effects : ¬ GenuineConflictAt suspendsEffects noRights appealedOrder :=
  not_genuine_of_settled (Or.inl settled_if_suspends_effects)

end BihLaw.Findings.Bih0093
