import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0105 (rejected): payment of a bank's founding capital: into the Agency's account at the Central Bank (ZoB čl. 13 st. 1 tač. d) vs foreign-currency payments into the Agency's account at a commercial bank in the FBiH (Odluka o dozvoli za rad banke čl. 11 st. 2 tač. d)

Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26; the text in `corpus/` has the amendments
applied) and the FBiH banking agency's Odluka o uslovima i postupku za izdavanje, odbijanje izdavanja i
ukidanje dozvole za rad banke (Službene novine Federacije BiH 90/17). Examined in MH-334.

The law: 'Agencija će odbiti zahtjev za izdavanje dozvole za rad banke ako: … d) iznos uplaćenog osnivačkog
kapitala propisan ovim zakonom nije prethodno uplaćen na račun Agencije kod Centralne banke pod uslovima
propisanim od Agencije' (čl. 13 st. 1 tač. d); 'Dionice banke moraju biti u cijelosti uplaćene u novcu prije
registracije banke' (čl. 24 st. 3). The decision: the founders' notarised statements must contain 'navod
osnivača da će osnivački ulog uplatiti u roku od 7 dana od dana dostavljanja obavještenja Agencije o
pozitivnom rješenju zahtjeva. Uplata u stranoj valuti vrši se na račun Agencije kod poslovne banke u
Federaciji BiH, a u domaćoj valuti na račun Agencije kod Centralne banke Bosne i Hercegovine.' (čl. 11 st. 2
tač. d); the Agency 'će odbiti zahtjev … ako: a) nisu ispunjeni uslovi i nije dostavljena dokumentacija za
izdavanje dozvole za rad propisani Zakonom, ovom odlukom i drugim propisima Agencije; … e) iznos uplaćenog
Zakonom propisanog osnivačkog kapitala nije prethodno uplaćen na račun Agencije u skladu sa propisanim
uslovima' (čl. 14 st. 1).

Why rejected. The candidate reads čl. 11 st. 2 tač. d as letting founders meet the capital condition of the
licence by paying in foreign currency into the Agency's account at a commercial bank, which the law makes a
ground for refusal (`literal_collides`, `literal_genuine` record that reading). The decision says where a
foreign-currency payment goes; it does not oblige anyone to pay in foreign currency, and it does not say that
such a payment suffices for the licence. On the contrary, its own čl. 14 st. 1 tač. a keeps every condition
the law prescribes as a ground for refusal, the Central Bank account of čl. 13 st. 1 tač. d among them.
Founders who pay in KM into the Agency's account at the Central Bank honour both texts and keep their
licence (`km_honours_both`); in every situation, refusing a licence where the capital went to a commercial
bank honours both too (`compatible`). Whether the decision's route for foreign currency is useful (the
Central Bank accepts foreign-currency deposits from institutions of BiH and agencies the competent ministry
names, Zakon o Centralnoj banci čl. 54) is a practical question, not a collision.

On timing: the decision has the founders pay within 7 days of the Agency's notice of a positive outcome of
the request, and čl. 14 st. 1 tač. e still requires the capital to be 'prethodno uplaćen' before the
licence; read together the notice precedes the decision granting the licence, so the decision does not
license before payment.

Modelling choices.
* Situation: a request for a licence whose founders pay the founding capital in money, in foreign currency
  or in KM.
* Conduct: the account the capital is paid into (the Agency's account at the Central Bank or at a commercial
  bank) and whether the Agency grants the licence.
-/

namespace BihLaw.Findings.Bih0105

/-- A request for a bank licence; the founders pay the founding capital in money. -/
structure Case where
  /-- The founders pay in a foreign currency (else in KM). -/
  foreignCurrency : Bool
  deriving Repr

/-- The account the capital is paid into, and the Agency's decision. -/
structure Conduct where
  /-- Into the Agency's account at the Central Bank of BiH (else at a commercial bank in the FBiH). -/
  intoCentralBank : Bool
  /-- The Agency grants the licence. -/
  licensed : Bool
  deriving Repr

def zobSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

def odlukaSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Odluka o uslovima i postupku za izdavanje, odbijanje izdavanja i ukidanje dozvole za rad banke",
    gazette := "Službene novine Federacije BiH 90/17", article }

/-- ZoB čl. 13 st. 1 tač. d: "Agencija će odbiti zahtjev za izdavanje dozvole za rad banke ako: … iznos
uplaćenog osnivačkog kapitala propisan ovim zakonom nije prethodno uplaćen na račun Agencije kod Centralne
banke pod uslovima propisanim od Agencije".

Conditions encoded: a request for a licence (the type). Compliant: a licence only where the capital was paid
into the Agency's account at the Central Bank. -/
def refuseUnlessCentralBank : Norm Case Conduct :=
  { source := zobSource "čl. 13 st. 1 tač. d"
    scope := fun _ => True
    deontic := .duty fun _ c => c.licensed = true → c.intoCentralBank = true }

/-- Decision čl. 11 st. 2 tač. d: "Uplata u stranoj valuti vrši se na račun Agencije kod poslovne banke u
Federaciji BiH, a u domaćoj valuti na račun Agencije kod Centralne banke Bosne i Hercegovine."

Conditions encoded: a request for a licence (the type), the currency in the situation. Compliant: the
account that goes with the currency. -/
def accountByCurrency : Norm Case Conduct :=
  { source := odlukaSource "čl. 11 st. 2 tač. d"
    scope := fun _ => True
    deontic := .duty fun s c => c.intoCentralBank = !s.foreignCurrency }

/-- Decision čl. 11 st. 2 tač. d read as the candidate reads it: a foreign-currency payment into the
commercial-bank account meets the capital condition, and the licence may be granted on it. -/
def literalPermission : Norm Case Conduct :=
  { source := odlukaSource "čl. 11 st. 2 tač. d"
    scope := fun s => s.foreignCurrency = true
    deontic := .permission fun _ c => c.intoCentralBank = false ∧ c.licensed = true }

def euroPayment : Case := { foreignCurrency := true }

theorem literal_collides : Collide literalPermission refuseUnlessCentralBank euroPayment :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    ⟨⟨false, true⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion (h rfl)⟩⟩

/-- On that reading the collision would be genuine: a bylaw against its law, neither yielding. -/
theorem literal_genuine : GenuineConflict literalPermission refuseUnlessCentralBank :=
  ⟨euroPayment, literal_collides, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Why rejected: in every situation some conduct honours both: the capital goes to the account the
decision names for its currency, and the licence is granted only if that is the Central Bank account. -/
theorem compatible (s : Case) : ¬ Collide refuseUnlessCentralBank accountByCurrency s :=
  fun ⟨_, _, h⟩ => h ⟨!s.foreignCurrency, false⟩ ⟨fun e => Bool.noConfusion e, rfl⟩

/-- Founders who pay in KM into the Central Bank account honour both and may be licensed. -/
theorem km_honours_both :
    (({ intoCentralBank := true, licensed := true } : Conduct).licensed = true →
        ({ intoCentralBank := true, licensed := true } : Conduct).intoCentralBank = true) ∧
      ({ intoCentralBank := true, licensed := true } : Conduct).intoCentralBank =
        !({ foreignCurrency := false } : Case).foreignCurrency :=
  ⟨fun _ => rfl, rfl⟩

end BihLaw.Findings.Bih0105
