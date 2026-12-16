import BihLaw.Search

/-!
# BihLaw.Benchmark.Bih0099

MH-388 (Lexifina 8f), finite-case re-encoding 2 of 3: a certified permission conflict encoded afresh
from the corpus text into the finite-case search's permission adapter (`BihLaw.Search.MixedNorm`),
written before the existing modules of BIH-0099 were opened.

Acts read (`corpus/fbih/zakon-o-bankama`,
`corpus/fbih/odluka-o-uslovima-i-postupku-za-izdavanje-odbijanje-izdavanja-i-ukidanje-dozvole-za-rad-banke`):
Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26; neither amendment touches čl. 8,
9, 24 or 25) and the Banking Agency's Odluka o uslovima i postupku za izdavanje, odbijanje izdavanja i
ukidanje dozvole za rad banke (Službene novine Federacije BiH 90/17), adopted under ZoB čl. 10, 13 and
248 (preamble).

ZoB čl. 24 st. 3: "Dionice banke moraju biti u cijelosti uplaćene u novcu prije registracije banke, kao
i prilikom svakog slјedećeg povećanja ukupne vrijednosti dionica." čl. 25 st. 1: "Dionice banke ne moraju
biti uplaćene u novcu ako se ukupna vrijednost kapitala banke povećava: a) zbog provođenja statusne
promjene banke, ako je za to pribavljena prethodna saglasnost Agencije, b) pretvaranjem instrumenata
kapitala …, c) ulogom u stvarima/nenovčanim ulogom za koji ulog je pribavljena prethodna saglasnost
Agencije, d) nenovčanim ulogom radi provođenja naloga Agencije …, e) iz vlastitih sredstava …".
čl. 25 st. 4: "Sticanje dionica banke u nenovčanom ulogu propisat će Agencija." (a delegation within
the article on increases; it does not say the Agency may depart from čl. 24 st. 3, so no `yields`).

Odluka čl. 11 st. 3: "Osnivači prilažu i notarski ovjerenu izjavu o ulogu u stvarima i pravima, koji će
služiti neposredno i isključivo bankarskim poslovima, odnosno poslovnoj funkciji banke (zgrada,
poslovni prostor, računarska oprema i slična imovina). … Ako je u pitanju nekretnina, ona ne smije biti
opterećena hipotekom … Ako su u pitanju prava po osnovu vrijednosnih papira, ona ne smiju biti
opterećena založnim pravom niti blokirana … Izjava osnivača mora biti potpisana sa naznakom da će u roku
od 15 dana od dana registracije banke kod nadležnog suda pokrenuti proceduru prijenosa vlasništva nad
nekretninama na banku … Vrijednost kapitala uloženog u stvarima i pravima ne može iznositi više od 30%
kapitala uloženog u novcu." "Osnivači" are those who apply for the licence of a bank to be founded
(čl. 3 st. 1, čl. 6). Read as a **permission**: founders may contribute part of the founding capital
in things and rights, transferred after registration (st. 4: if the transfer is not started or the bank
does not acquire them, the value is paid in cash within 30 days "od dana upisa banke u registar").

Kept explicit:
* situation: shares of an FBiH bank being paid in: the stage (founding, before registration; a later
  increase of the shares' total value; an increase on a ground of ZoB čl. 25 st. 1 with the Agency's
  consent where it asks for one: a three-valued feature, since a čl. 25 ground exists only on an
  increase); whether the things and rights offered serve "neposredno i isključivo bankarskim
  poslovima"; whether they are encumbered (real estate under mortgage, securities rights pledged or
  blocked).
* conduct: whether some of the capital is contributed in things and rights rather than paid in full in
  cash before registration (the articles' own classes: "u novcu" against "u stvarima i pravima").
* outside the search: the 30 % cap (a bound computed from the cash capital) and Odluka čl. 14 st. 1
  tač. e (the licence is refused if the "iznos uplaćenog Zakonom propisanog osnivačkog kapitala" was not
  paid to the Agency's account: on this reading the statutory minimum of ZoB čl. 24 st. 2, 15.000.000 KM,
  is paid in cash). Both narrow the permission without emptying it: contributions in kind above the
  minimum and up to 30 % of the cash capital remain allowed.
* norms: ZoB čl. 24 st. 3 (a duty: no contribution in kind, at founding and at every increase), with
  čl. 25 st. 1 as its `Exception`; Odluka čl. 11 st. 3 (a permission: in kind, at founding, the things
  serving banking business, unencumbered).
* left out, with the reason: ZoB čl. 8 tač. e and čl. 9 st. 2 tač. c (and Odluka čl. 7 st. 1 tač. e,
  tač. i, čl. 8 st. 1 tač. c) require the founding contract and the statute to give "opis i procjenu
  vrijednosti uloga u stvarima i pravima". They govern the contents of those documents, not how shares
  are paid; read as an implied permission of contributions in kind at founding they would put the
  conflict inside the law itself. Not taken here; a reading worth the comparison. Odluka čl. 11 st. 4 (pay
  the value in cash after registration) and st. 5 (valuing securities) follow from st. 3.
* exceptions read article by article: ZoB čl. 25 st. 1 for čl. 24 st. 3 (increases only); none for
  Odluka čl. 11 st. 3 (čl. 14, refusal of the licence, and čl. 15–16 take nothing out of it).
* **Added after the comparison with the existing modules (MH-388):** ZoB čl. 252 ("Postupci za izdavanje
  dozvole za rad banke … koji su započeti do dana stupanja na snagu ovog zakona, završiće se u skladu sa
  odredbama Zakona o bankama" of 1998–2013) was not read by the fresh encoding; the cross-check module
  encodes it as an `Exception` of both norms. Situation type restriction, the same for every norm:
  licence procedures begun after ZoB 27/17 entered into force. No search answer or proof changes.

Results: over all 12 situations the search finds 2 entries: ZoB čl. 24 st. 3 against Odluka čl. 11
st. 3 at founding, things serving banking business, unencumbered (1 situation), both orders. On an
increase the Odluka says nothing, and on a čl. 25 ground the law's exception holds. Law against bylaw,
`unsettled_of_rank_ne`. Repaired control: čl. 11 st. 3 for an increase on a čl. 25 ground only is
verified clean (`repaired`).
-/

namespace BihLaw.Benchmark.Bih0099

open BihLaw.Search

/-- When the shares are paid in. -/
inductive Stage where
  /-- Founding: before registration of the bank. -/
  | founding
  /-- A later increase of the total value of the shares, on no ground of ZoB čl. 25 st. 1. -/
  | increase
  /-- An increase on a ground of ZoB čl. 25 st. 1 (with the Agency's consent where it asks for one). -/
  | increase25
  deriving DecidableEq, Repr

structure Case where
  stage : Stage
  /-- The things and rights serve directly and exclusively banking business (Odluka čl. 11 st. 3). -/
  banking : Bool
  /-- Real estate under mortgage, or securities rights pledged or blocked (čl. 11 st. 3). -/
  encumbered : Bool
  deriving DecidableEq, Repr

def stages : Enumeration Stage := ⟨[.founding, .increase, .increase25], fun k => by cases k <;> simp⟩

def allCases : Enumeration Case :=
  ((stages.prod Enumeration.bool).prod Enumeration.bool).map (fun p => ⟨p.1.1, p.1.2, p.2⟩)
    (fun ⟨k, b, e⟩ => ⟨((k, b), e), rfl⟩)

def zob (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

def odluka (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Odluka o uslovima i postupku za izdavanje, odbijanje izdavanja i ukidanje dozvole za rad banke",
    gazette := "Službene novine Federacije BiH 90/17", article }

/-- A norm fixing (`.duty`) or allowing (`.permission`) `v` where `test` holds, with its exceptions. -/
def mk (src : Source) (k : Stance) (test : Case → Bool) (v : Bool)
    (excs : List (Source × (Case → Bool)) := []) : MixedNorm Case Bool where
  norm := { source := src, scope := fun s => test s = true,
            exceptions := excs.map fun e => { source := e.1, holds := fun s => e.2 s = true },
            deontic := k.deontic fun _ c => c = v }
  stance := k
  test := fun s => test s && excs.all fun e => !e.2 s
  value := fun _ => v
  test_iff := fun s => by
    simp only [Norm.applies, Bool.and_eq_true, List.all_eq_true, Bool.not_eq_true', List.mem_map]
    constructor
    · rintro ⟨h, hx⟩
      refine ⟨h, ?_⟩
      rintro _ ⟨e, he, rfl⟩ hs
      have := hx e he
      simp_all
    · rintro ⟨h, hx⟩
      refine ⟨h, fun e he => ?_⟩
      have := hx _ ⟨e, he, rfl⟩
      cases h' : e.2 s <;> simp_all
  fixes := rfl

/-- ZoB čl. 24 st. 3: shares paid in full in cash, before registration and at every increase; except
the increases of čl. 25 st. 1. Value: `false` (nothing in kind). -/
def law : MixedNorm Case Bool :=
  mk (zob "čl. 24 st. 3") .duty (fun _ => true) false
    [(zob "čl. 25 st. 1", fun s => s.stage == .increase25)]

/-- Odluka čl. 11 st. 3: founders may contribute things and rights serving banking business,
unencumbered, transferred after registration. Value: `true` (some capital in kind). -/
def inKind : MixedNorm Case Bool :=
  mk (odluka "čl. 11 st. 3") .permission
    (fun s => s.stage == .founding && s.banking && !s.encumbered) true

def norms : List (MixedNorm Case Bool) := [law, inKind]

/-- **The search answer over every situation.** -/
theorem search : MixedNorm.report norms allCases.all =
    [(⟨.founding, true, false⟩, "čl. 24 st. 3", "čl. 11 st. 3"),
     (⟨.founding, true, false⟩, "čl. 11 st. 3", "čl. 24 st. 3")] := by decide

/-- The witness: founders of a new bank offering an unencumbered business building. -/
def point : Case := ⟨.founding, true, false⟩

theorem found : (point, law.toDRule, inKind.toDRule) ∈ MixedNorm.collisions norms allCases.all :=
  MixedNorm.mem_of_collide (List.Mem.head _) (List.Mem.tail _ (List.Mem.head _))
    (allCases.complete _) ((MixedNorm.collide_iff _ _ _).2 ⟨rfl, rfl, by decide⟩)

/-- Law against bylaw: neither yields (ZoB čl. 25 st. 4 is a delegation). -/
theorem unsettled : ¬ Settled law.norm inKind.norm ∧ ¬ Settled inKind.norm law.norm :=
  unsettled_of_rank_ne (by decide) (fun h => nomatch h) (fun h => nomatch h)

/-- **Genuine**: at founding the law requires every share paid in cash before registration, the
Odluka allows part of the founding capital in a building transferred after registration. -/
theorem genuine : GenuineConflictAt law.norm inKind.norm point :=
  (Candidate.ofMixedMem found).genuine unsettled.1 unsettled.2

theorem conflict : GenuineConflict law.norm inKind.norm := ⟨point, genuine⟩

/-- On an increase on a čl. 25 st. 1 ground, the law's own exception defeats it. -/
theorem exception_increase25 :
    ¬ GenuineConflictAt law.norm inKind.norm ⟨.increase25, true, false⟩ :=
  not_genuine_of_defeated (.inl ⟨_, List.Mem.head _, rfl⟩)

/-- Repaired control: contributions in kind only on an increase on a čl. 25 st. 1 ground. -/
def inKindRepaired : MixedNorm Case Bool :=
  mk (odluka "čl. 11 st. 3 (repaired)") .permission
    (fun s => s.stage == .increase25 && s.banking && !s.encumbered) true

def repairedNorms : List (MixedNorm Case Bool) := [law, inKindRepaired]

theorem repaired_search : (MixedNorm.collisions repairedNorms allCases.all).isEmpty := by decide

/-- The repaired list: no two of the norms collide in any situation. -/
theorem repaired : ∀ a ∈ repairedNorms, ∀ b ∈ repairedNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  (MixedNorm.noCollision_iff _ allCases).1 (List.isEmpty_iff.1 repaired_search)

end BihLaw.Benchmark.Bih0099
