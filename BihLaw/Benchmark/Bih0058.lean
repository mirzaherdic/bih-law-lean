import BihLaw.Search

/-!
# BihLaw.Benchmark.Bih0058

MH-384 (Lexifina 8d), finite-case re-encoding 1 of 3: a certified permission conflict encoded afresh
from the corpus text into the finite-case search's permission adapter (`BihLaw.Search.MixedNorm`),
written before the existing modules of BIH-0058 were opened.

Acts read (`corpus/rs/zakon-o-radu`, `corpus/rs/pravilnik-o-registraciji-kolektivnih-ugovora`): Zakon o
radu (Službeni glasnik Republike Srpske 1/16 … 59/26, amendments applied by hand, `meta.json`) and the
Minister's Pravilnik o registraciji kolektivnih ugovora (Službeni glasnik Republike Srpske 40/16),
adopted "На основу члана 255. Закона о раду" (preamble).

ZoR čl. 239 st. 1: "Kolektivni ugovor se zaključuje kao opšti, posebni i kolektivni ugovor kod
poslodavca." čl. 240 st. 4: "Kolektivni ugovor kod poslodavca zaključuju poslodavac i reprezentativni
sindikati kod poslodavca."

ZoR čl. 255 st. 1: "Kolektivni ugovori, kao i njihove izmjene i dopune, registruju se kod
ministarstva." St. 2: "Sadržinu i postupak registracije kolektivnih ugovora pravilnikom propisuje
ministar."

Pravilnik čl. 1: "Овим правилником прописују се поступак и начин уписа колективних уговора у Регистар
колективних уговора (у даљем тексту: Регистар), који води Министарствo рада и борачко-инвалидске
заштите". čl. 2 st. 1: "У Регистар се, прије упућивања на објављивање у “Службени гласник Републике
Српске”, уписују Општи колективни уговор и посебни колективни уговори за подручје, области или грану
…, као и њихове накнадне измјене и допуне." St. 2: "Колективни уговор код послодавца, као и његове
измјене могу се уписати у Регистар уколико је таква могућност предвиђена тим колективним уговором."

Kept explicit:
* situation: one collective agreement, by its kind (čl. 239 st. 1: general, special, employer-level)
  and whether the agreement itself provides for entry in the Register (Pravilnik čl. 2 st. 2).
  Situation type restriction, the same for every norm: the agreement itself, not a later amendment
  (amendments and supplements are governed alike by čl. 255 st. 1 and by Pravilnik čl. 2 and čl. 5;
  leaving them out removes no case of the collision).
* conduct: whether the agreement is registered. Reading: registration "kod ministarstva" (law) is
  entry in the Register the Ministry keeps (Pravilnik čl. 1, čl. 7: "врши упис у Регистар").
* norms: the law's duty (čl. 255 st. 1, every kind); Pravilnik čl. 2 st. 1 (a duty for general and
  special agreements); čl. 2 st. 2 as a **permission** for an employer-level agreement that provides
  for entry: "могу се уписати" read as facultative, so leaving it unregistered is allowed (the value
  the permission allows here is `false`); and čl. 2 st. 2 **a contrario** for an employer-level
  agreement that does not provide for entry: it is not entered (a duty fixing `false`; a reading, put in
  the citation).
* priority data: law čl. 1 st. 1 "… ako posebnim zakonima nije drugačije određeno" is a `yields` clause
  towards other RS laws, not towards a bylaw (set so; it does not reach the Pravilnik). No clause of the
  Pravilnik yields or overrides.
* exceptions read article by article: none. In the law "registr…" occurs in čl. 2, 5, 47 (employment
  contracts outside the employer's premises), 234–235 (trade-union registration), 255, 256; only
  čl. 255 concerns collective agreements, and čl. 256 (publication after registration) carves nothing
  out. The Pravilnik (nine articles) has no exception to čl. 2.

Results: over all six situations the search finds the law against čl. 2 st. 2 in both employer-level
situations (the permission where the agreement provides for entry, the a contrario duty where it
does not), both orders, and nothing else: Pravilnik čl. 2 st. 1 agrees with the law. The permission
entry is carried to `GenuineConflictAt` (law against bylaw, `unsettled_of_rank_ne`), the a contrario
entry too (`genuine_aContrario`). Repaired control: čl. 2 st. 2 as a duty to enter every employer-level
agreement is verified clean over the enumeration (`repaired`).
-/

namespace BihLaw.Benchmark.Bih0058

open BihLaw.Search

/-- The kinds of collective agreement (ZoR čl. 239 st. 1). -/
inductive Kind where
  | general
  | special
  | employer
  deriving DecidableEq, Repr

/-- One collective agreement (restriction in the header). -/
structure Agreement where
  kind : Kind
  /-- The agreement itself provides for entry in the Register (Pravilnik čl. 2 st. 2). -/
  provides : Bool
  deriving DecidableEq, Repr

def kinds : Enumeration Kind := ⟨[.general, .special, .employer], fun k => by cases k <;> simp⟩

def allCases : Enumeration Agreement :=
  (kinds.prod Enumeration.bool).map (fun p => ⟨p.1, p.2⟩) (fun ⟨k, b⟩ => ⟨(k, b), rfl⟩)

def zor (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o radu",
    gazette := "Službeni glasnik Republike Srpske 1/16, 66/18, 91/21, 119/21, 112/23, 39/24, 28/26, 59/26",
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Pravilnik o registraciji kolektivnih ugovora",
    gazette := "Službeni glasnik Republike Srpske 40/16", article }

/-- A norm without exceptions fixing (`.duty`) or allowing (`.permission`) the value `v` where
`test` holds. -/
def plain (src : Source) (k : Stance) (test : Agreement → Bool) (v : Bool)
    (yields : Source → Prop := fun _ => False) : MixedNorm Agreement Bool where
  norm := { source := src, scope := fun s => test s = true, yields := yields,
            deontic := k.deontic fun _ c => c = v }
  stance := k
  test := test
  value := fun _ => v
  test_iff := fun _ => ⟨fun h => ⟨h, fun _ he => nomatch he⟩, fun h => h.1⟩
  fixes := rfl

/-- ZoR čl. 255 st. 1: every collective agreement is registered with the Ministry. Yields, by čl. 1
st. 1, to other RS laws ("ako posebnim zakonima nije drugačije određeno"). -/
def law : MixedNorm Agreement Bool :=
  plain (zor "čl. 255 st. 1") .duty (fun _ => true) true
    (yields := fun src => src.jurisdiction = .rs ∧ src.rank = .law ∧ src.act ≠ "Zakon o radu")

/-- Pravilnik čl. 2 st. 1: general and special agreements are entered in the Register. -/
def generalSpecial : MixedNorm Agreement Bool :=
  plain (pravilnik "čl. 2 st. 1") .duty (fun s => s.kind != .employer) true

/-- Pravilnik čl. 2 st. 2: an employer-level agreement "може се уписати" if it provides so; read as
facultative, it may also stay unregistered. -/
def mayRegister : MixedNorm Agreement Bool :=
  plain (pravilnik "čl. 2 st. 2") .permission (fun s => s.kind == .employer && s.provides) false

/-- Pravilnik čl. 2 st. 2 a contrario: an employer-level agreement that does not provide for entry
is not entered. -/
def notEntered : MixedNorm Agreement Bool :=
  plain (pravilnik "čl. 2 st. 2 (a contrario)") .duty (fun s => s.kind == .employer && !s.provides) false

def norms : List (MixedNorm Agreement Bool) := [law, generalSpecial, mayRegister, notEntered]

/-- **The search answer over every situation.** -/
theorem search : MixedNorm.report norms allCases.all =
    [(⟨.employer, false⟩, "čl. 255 st. 1", "čl. 2 st. 2 (a contrario)"),
     (⟨.employer, false⟩, "čl. 2 st. 2 (a contrario)", "čl. 255 st. 1"),
     (⟨.employer, true⟩, "čl. 255 st. 1", "čl. 2 st. 2"),
     (⟨.employer, true⟩, "čl. 2 st. 2", "čl. 255 st. 1")] := by decide

/-- The permission entry. -/
theorem found :
    (⟨.employer, true⟩, law.toDRule, mayRegister.toDRule) ∈ MixedNorm.collisions norms allCases.all :=
  MixedNorm.mem_of_collide (List.Mem.head _) (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)))
    (allCases.complete _) ((MixedNorm.collide_iff _ _ _).2 ⟨rfl, rfl, by decide⟩)

/-- Law against bylaw: the law yields only to RS laws, the Pravilnik to nothing. -/
theorem unsettled : ¬ Settled law.norm mayRegister.norm ∧ ¬ Settled mayRegister.norm law.norm :=
  unsettled_of_rank_ne (by decide) (fun h => by obtain ⟨_, h, _⟩ := h; cases h) (fun h => nomatch h)

/-- **Genuine**: an employer-level collective agreement that provides for entry in the Register; the
law requires it registered, the Pravilnik leaves it to the parties. -/
theorem genuine : GenuineConflictAt law.norm mayRegister.norm ⟨.employer, true⟩ :=
  (Candidate.ofMixedMem found).genuine unsettled.1 unsettled.2

theorem conflict : GenuineConflict law.norm mayRegister.norm := ⟨_, genuine⟩

/-- The a contrario entry: an employer-level agreement that does not provide for entry. -/
theorem found_aContrario :
    (⟨.employer, false⟩, law.toDRule, notEntered.toDRule) ∈ MixedNorm.collisions norms allCases.all :=
  MixedNorm.mem_of_collide (List.Mem.head _)
    (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _))))
    (allCases.complete _) ((MixedNorm.collide_iff _ _ _).2 ⟨rfl, rfl, by decide⟩)

theorem genuine_aContrario : GenuineConflictAt law.norm notEntered.norm ⟨.employer, false⟩ :=
  have h := unsettled_of_rank_ne (a := law.norm) (b := notEntered.norm) (by decide)
    (fun h => by obtain ⟨_, h, _⟩ := h; cases h) (fun h => nomatch h)
  (Candidate.ofMixedMem found_aContrario).genuine h.1 h.2

/-- Repaired control: Pravilnik čl. 2 st. 2 as "Колективни уговор код послодавца … уписују се у
Регистар" (a duty for every employer-level agreement). -/
def employerRepaired : MixedNorm Agreement Bool :=
  plain (pravilnik "čl. 2 st. 2 (repaired)") .duty (fun s => s.kind == .employer) true

def repairedNorms : List (MixedNorm Agreement Bool) := [law, generalSpecial, employerRepaired]

theorem repaired_search : (MixedNorm.collisions repairedNorms allCases.all).isEmpty := by decide

/-- The repaired list: no two of the norms collide in any situation. -/
theorem repaired : ∀ a ∈ repairedNorms, ∀ b ∈ repairedNorms, ∀ s, ¬ Collide a.norm b.norm s :=
  (MixedNorm.noCollision_iff _ allCases).1 (List.isEmpty_iff.1 repaired_search)

end BihLaw.Benchmark.Bih0058
