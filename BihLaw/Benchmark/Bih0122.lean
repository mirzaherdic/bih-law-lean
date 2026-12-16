import BihLaw.Search

/-!
# BihLaw.Benchmark.Bih0122

MH-384 (Lexifina 8d), finite-case re-encoding 2 of 3: a certified permission conflict encoded afresh
from the corpus text into the finite-case search's permission adapter (`BihLaw.Search.MixedNorm`),
written before the existing modules of BIH-0122 were opened.

Acts read: Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (Službeni glasnik
BiH 13/24, `corpus/state/…`); the FBiH Banking Agency's Odluka o upravljanju rizikom od pranja novca i
finansiranja terorističkih aktivnosti (Službene novine Federacije BiH 79/24, `corpus/fbih/…`) and the RS
Banking Agency's decision of the same title (Službeni glasnik Republike Srpske 22/24, `corpus/rs/…`).

Law čl. 14 st. 1: "Provjeru identiteta klijenta i stvarnog vlasnika iz člana 11. ovog zakona obveznik iz
člana 5. ovog zakona dužan je izvršiti prije uspostave poslovnog odnosa ili izvršenja transakcije."
St. 2: "Izuzetno od stava (1) ovog člana obveznik može provjeru identiteta klijenta i stvarnog vlasnika
izvršiti u toku uspostave poslovnog odnosa ako je to potrebno kako ne bi došlo do prekida uobičajenog
poslovanja i u slučaju gdje je rizik od pranja novca i finansiranja terorizma nizak. …" St. 3:
"Izuzetno od stava (1) ovog člana, obveznik koji je finansijska institucija, može otvoriti račun pod
uslovom da postoje odgovarajući zaštitni mehanizmi koji osiguravaju da klijenti ili neko u njihovo ime ne
provodi transakcije dok nije postignuta potpuna usklađenost sa zahtjevima identifikacije i praćenja
utvrđenim u članu 11. stav (1) tač. a), b) i c)."

FBiH Odluka čl. 17 st. 5: "Verifikacija identiteta klijenta se mora okončati prije uspostave poslovnog
odnosa ili izvršenja transakcije. Izuzetno, obveznik može verifikaciju izvršiti u toku uspostave
poslovnog odnosa ako je to potrebno kako ne bi došlo do prekida uobičajenog poslovanja i u slučaju gdje
je rizik nizak. …" St. 6: "Izuzetno od stava (5) ovog člana obveznici, mogu uspostaviti poslovni odnos
pod uslovom da postoje odgovarajući zaštitni mehanizmi koji osiguravaju da klijenti ili neko u njihovo
ime ne provodi transakcije dok nije postignuta potpuna usklađenost sa Zakonom propisanim zahtjevima o
identifikaciji i praćenju." The RS decision's čl. 17 st. 5–6 say the same in Cyrillic ("Изузетно од
става 5. овог члана обвезници, могу успоставити пословни однос под условом да постоје одговарајући
заштитни механизми …").

Scope: each decision applies to the obliged entities its Agency supervises (FBiH čl. 3 st. 1: "a) banke i
bankarske grupe, b) mikrokreditne organizacije, lizing društva, mjenjače, faktoring društva;" and others
under the Agency's supervision; RS čl. 3 st. 1: banks, microcredit organisations, leasing providers,
e-money institutions and others under the Agency's supervision); all are obliged entities of law čl. 5
st. 1. Terms have the law's meaning (FBiH čl. 2 st. 1). Law čl. 4 tač. pp: "finansijske institucije" are
"pravna lica u finansijskom sektoru", notably banks, microcredit organisations, "lica koja obavljaju
poslove finansijskog lizinga" and others mainly in financial business; exchange offices and e-money
institutions are not named, so whether the obliged entity is a financial institution stays a feature.
čl. 4 tač. m: a "poslovni odnos" is a relationship expected to last; a loan or leasing contract is one, and
is not the opening of an account. (The fresh encoding, commit 96c5aa3, said the law has no definition of
financial institution; that was wrong, found on comparison, and changes no norm or proof.)

Kept explicit:
* situation: an obliged entity under one of the two decisions, about to establish a business
  relationship with a new client: which Agency supervises it (so which decision binds it), whether it is
  a financial institution (law čl. 14 st. 3), whether the relationship is the opening of an account, and
  whether safeguards are in place that keep the client from transacting until identification is
  complete (law st. 3, decisions st. 6).
* situation type restriction, the same for every norm: the client's risk has **not** been assessed as
  low. This leaves out law čl. 14 st. 2 and the decisions' st. 5 second sentence (verification during
  establishment, "potrebno kako ne bi došlo do prekida uobičajenog poslovanja" and low risk), and law
  čl. 13 (e-money issuers exempt where the risk is assessed low). Their conditions are evaluative and
  the adapter needs a decidable test; and st. 2 widens the lawful conduct (before *or* during) without
  lifting the prohibition of establishing first, which a norm fixing one value cannot say. Within st. 2
  the collision below would remain (st. 6 allows establishing first there too); it is not searched.
* conduct: whether the relationship is established (the account opened) before verification of
  identity is complete.
* norms: law čl. 14 st. 1 (duty: not first), with st. 3 as an `Exception`; law čl. 14 st. 3 as a
  **permission** (establish first: open the account); per decision, čl. 17 st. 5 first sentence (duty: not
  first) with st. 6 as an `Exception`, and st. 6 as a **permission** (establish first).
* priority data: state law against entity bylaws, no `yields` or `overrides` read in any of them (the
  decisions' "Izuzetno od stava (5)" refers to their own st. 5).
* exceptions read article by article: law čl. 14 st. 2 (left out by the restriction) and st. 3 are the
  exceptions to st. 1; st. 4–6 (not establishing where measures cannot be carried out; termination;
  professions in court proceedings) restate or narrow duties and carve nothing out of st. 1 for the
  cases here; čl. 13 (left out by the restriction). In each decision only st. 5 second sentence (left
  out) and st. 6.

Results: over all sixteen situations the search finds law čl. 14 st. 1 against each decision's st. 6
wherever safeguards are in place and the case is not a financial institution opening an account (three
situations per decision, both orders), and nothing else: law st. 3 never meets a decision's st. 5 (st. 6
defeats it wherever st. 3 applies). The entry "FBiH bank, relationship other than an account,
safeguards" is carried to `GenuineConflictAt` (`genuine`, law against bylaw, `unsettled_of_rank_ne`); the
RS decision likewise (`genuine_rs`). With a financial institution opening an account, law st. 3 defeats
st. 1 (`exception_account`). Repaired control: the decisions' st. 6 worded as law st. 3 is verified
clean over the enumeration (`repaired`).
-/

namespace BihLaw.Benchmark.Bih0122

open BihLaw.Search

/-- The Agency that supervises the obliged entity, so the decision that binds it. -/
inductive Agency where
  | fbih
  | rs
  deriving DecidableEq, Repr

/-- An obliged entity about to establish a business relationship (restrictions in the header). -/
structure Case where
  agency : Agency
  /-- The obliged entity is a financial institution (law čl. 14 st. 3). -/
  financialInstitution : Bool
  /-- The relationship is the opening of an account. -/
  account : Bool
  /-- Safeguards keep the client from transacting until identification is complete. -/
  safeguards : Bool
  deriving DecidableEq, Repr

def agencies : Enumeration Agency := ⟨[.fbih, .rs], fun a => by cases a <;> simp⟩

def allCases : Enumeration Case :=
  (agencies.prod (Enumeration.bool.prod (Enumeration.bool.prod Enumeration.bool))).map
    (fun p => ⟨p.1, p.2.1, p.2.2.1, p.2.2.2⟩) (fun ⟨a, f, c, g⟩ => ⟨(a, f, c, g), rfl⟩)

def aml (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 13/24", article }

def odlukaF (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Odluka o upravljanju rizikom od pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službene novine Federacije BiH 79/24", article }

def odlukaR (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Odluka o upravljanju rizikom od pranja novca i finansiranja terorističkih aktivnosti (RS)",
    gazette := "Službeni glasnik Republike Srpske 22/24", article }

/-- A norm fixing (`.duty`) or allowing (`.permission`) `v` where `test` holds, with at most one
exception (`exc`: its source, and a test true where the exception holds). -/
def mk (src : Source) (k : Stance) (test : Case → Bool) (v : Bool)
    (exc : Option (Source × (Case → Bool)) := none) : MixedNorm Case Bool where
  norm := { source := src, scope := fun s => test s = true,
            exceptions := match exc with
              | none => []
              | some (e, t) => [{ source := e, holds := fun s => t s = true }],
            deontic := k.deontic fun _ c => c = v }
  stance := k
  test := fun s => match exc with
    | none => test s
    | some (_, t) => test s && !t s
  value := fun _ => v
  test_iff := fun s => by
    cases exc with
    | none => exact ⟨fun h => ⟨h, fun _ he => nomatch he⟩, fun h => h.1⟩
    | some p =>
      obtain ⟨e, t⟩ := p
      simp only [Norm.applies, List.mem_singleton, forall_eq, Bool.and_eq_true, Bool.not_eq_true']
      cases t s <;> simp
  fixes := rfl

/-- Law čl. 14 st. 3 as an exception: a financial institution opening an account, with safeguards. -/
def accountCase (s : Case) : Bool := s.financialInstitution && s.account && s.safeguards

/-- Law čl. 14 st. 1: verify before establishing; except st. 3. -/
def lawBefore : MixedNorm Case Bool :=
  mk (aml "čl. 14 st. 1") .duty (fun _ => true) false (some (aml "čl. 14 st. 3", accountCase))

/-- Law čl. 14 st. 3: a financial institution may open an account first, with safeguards. -/
def lawAccount : MixedNorm Case Bool := mk (aml "čl. 14 st. 3") .permission accountCase true

/-- A decision's čl. 17 st. 5 first sentence (verify before), except its st. 6 (safeguards). -/
def decBefore (src : String → Source) (a : Agency) : MixedNorm Case Bool :=
  mk (src "čl. 17 st. 5") .duty (fun s => s.agency == a) false
    (some (src "čl. 17 st. 6", fun s => s.safeguards))

/-- A decision's čl. 17 st. 6: obliged entities may establish the relationship first, with safeguards. -/
def decFirst (src : String → Source) (a : Agency) : MixedNorm Case Bool :=
  mk (src "čl. 17 st. 6") .permission (fun s => s.agency == a && s.safeguards) true

def fBefore : MixedNorm Case Bool := decBefore odlukaF .fbih
def fFirst : MixedNorm Case Bool := decFirst odlukaF .fbih
def rBefore : MixedNorm Case Bool := decBefore odlukaR .rs
def rFirst : MixedNorm Case Bool := decFirst odlukaR .rs

def norms : List (MixedNorm Case Bool) := [lawBefore, lawAccount, fBefore, fFirst, rBefore, rFirst]

/-- A situation (agency, financial institution, account, safeguards). -/
abbrev c (a : Agency) (f o g : Bool) : Case := ⟨a, f, o, g⟩

/-- **The search answer over every situation.** -/
theorem search : MixedNorm.report norms allCases.all =
    [(c .fbih false false true, "čl. 14 st. 1", "čl. 17 st. 6"),
     (c .fbih false false true, "čl. 17 st. 6", "čl. 14 st. 1"),
     (c .fbih false true true, "čl. 14 st. 1", "čl. 17 st. 6"),
     (c .fbih false true true, "čl. 17 st. 6", "čl. 14 st. 1"),
     (c .fbih true false true, "čl. 14 st. 1", "čl. 17 st. 6"),
     (c .fbih true false true, "čl. 17 st. 6", "čl. 14 st. 1"),
     (c .rs false false true, "čl. 14 st. 1", "čl. 17 st. 6"),
     (c .rs false false true, "čl. 17 st. 6", "čl. 14 st. 1"),
     (c .rs false true true, "čl. 14 st. 1", "čl. 17 st. 6"),
     (c .rs false true true, "čl. 17 st. 6", "čl. 14 st. 1"),
     (c .rs true false true, "čl. 14 st. 1", "čl. 17 st. 6"),
     (c .rs true false true, "čl. 17 st. 6", "čl. 14 st. 1")] := by decide

/-- The witness: an FBiH bank (a financial institution) establishing a relationship other than an
account (say a loan) before verification, with safeguards. -/
def point : Case := c .fbih true false true

theorem found : (point, lawBefore.toDRule, fFirst.toDRule) ∈ MixedNorm.collisions norms allCases.all :=
  MixedNorm.mem_of_collide (List.Mem.head _)
    (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _))))
    (allCases.complete _) ((MixedNorm.collide_iff _ _ _).2 ⟨rfl, rfl, by decide⟩)

/-- State law against an entity bylaw, neither yielding. -/
theorem unsettled : ¬ Settled lawBefore.norm fFirst.norm ∧ ¬ Settled fFirst.norm lawBefore.norm :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **Genuine**: the law requires verification before the relationship (st. 3 reaches only accounts),
the FBiH decision allows establishing it first. -/
theorem genuine : GenuineConflictAt lawBefore.norm fFirst.norm point :=
  (Candidate.ofMixedMem found).genuine unsettled.1 unsettled.2

theorem conflict : GenuineConflict lawBefore.norm fFirst.norm := ⟨point, genuine⟩

theorem found_rs :
    (c .rs true false true, lawBefore.toDRule, rFirst.toDRule) ∈ MixedNorm.collisions norms allCases.all :=
  MixedNorm.mem_of_collide (List.Mem.head _)
    (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _
      (List.Mem.head _))))))
    (allCases.complete _) ((MixedNorm.collide_iff _ _ _).2 ⟨rfl, rfl, by decide⟩)

/-- The same for the RS decision. -/
theorem genuine_rs : GenuineConflictAt lawBefore.norm rFirst.norm (c .rs true false true) :=
  have h := unsettled_of_rank_ne (a := lawBefore.norm) (b := rFirst.norm) (by decide)
    (fun h => h) (fun h => h)
  (Candidate.ofMixedMem found_rs).genuine h.1 h.2

/-- A financial institution opening an account with safeguards: law st. 3 defeats st. 1. -/
theorem exception_account : ¬ GenuineConflictAt lawBefore.norm fFirst.norm (c .fbih true true true) :=
  not_genuine_of_defeated (.inl ⟨_, List.Mem.head _, rfl⟩)

/-- Repaired control: each decision's st. 6 worded as law čl. 14 st. 3 ("obveznik koji je finansijska
institucija može otvoriti račun …"), and its st. 5 excepting the same case. -/
def decBeforeRepaired (src : String → Source) (a : Agency) : MixedNorm Case Bool :=
  mk (src "čl. 17 st. 5 (repaired)") .duty (fun s => s.agency == a) false
    (some (src "čl. 17 st. 6 (repaired)", accountCase))

def decFirstRepaired (src : String → Source) (a : Agency) : MixedNorm Case Bool :=
  mk (src "čl. 17 st. 6 (repaired)") .permission (fun s => s.agency == a && accountCase s) true

def repairedNorms : List (MixedNorm Case Bool) :=
  [lawBefore, lawAccount, decBeforeRepaired odlukaF .fbih, decFirstRepaired odlukaF .fbih,
   decBeforeRepaired odlukaR .rs, decFirstRepaired odlukaR .rs]

theorem repaired_search : (MixedNorm.collisions repairedNorms allCases.all).isEmpty := by decide

/-- The repaired list: no two of the norms collide in any situation. -/
theorem repaired : ∀ a ∈ repairedNorms, ∀ b ∈ repairedNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  (MixedNorm.noCollision_iff _ allCases).1 (List.isEmpty_iff.1 repaired_search)

end BihLaw.Benchmark.Bih0122
