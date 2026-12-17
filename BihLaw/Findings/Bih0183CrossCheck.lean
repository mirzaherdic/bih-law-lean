import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0183, cross-check (MH-446)

Second formalization, written without reading `BihLaw.Findings.Bih0183` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-obaveznom-zdravstvenom-osiguranju/` and
`corpus/rs/pravilnik-o-postupku-stavljanja-promjeni-statusa-ili-brisanju-lijekova-sa-liste-lijekova-i-programa-lijekova/`.

**The law.** Zakon o obaveznom zdravstvenom osiguranju (Službeni glasnik Republike Srpske 93/22,
132/22, 67/26; no official consolidated text; čl. 40 st. 3 as 67/26 čl. 17 replaced it):

* čl. 38 st. 1: the medicines provided at the cost of compulsory insurance are those on four lists:
  "1) … Listi lijekova koji se izdaju na recept, 2) … Listi lijekova za ambulante porodične medicine i
  domove zdravlja, 3) … Listi lijekova koji se primjenjuju u bolničkoj zdravstvenoj zaštiti, 4) … Listi
  citotoksičnih, bioloških i pratećih lijekova".
* čl. 40 st. 1: "Prijedlog za stavljanje novog lijeka na liste lijekova iz člana 38. ovog Zakona Fondu
  može podnijeti nosilac dozvole za stavljanje lijeka u promet (u daljem tekstu: podnosilac prijedloga)."
* čl. 40 st. 2: "Izuzetno od stava 1. ovog člana u slučajevima kada ne postoji lijek koji ima dozvolu za
  stavljanje lijeka u promet, a kada je neophodan zbog zaštite zdravlja stanovništva, prijedlog … može
  podnijeti nadležna zdravstvena ustanova."
* čl. 40 st. 3: "Izuzetno od stava 1. ovog člana, novi lijek koji je od izuzetnog značaja za zdravlje
  stanovništva može se staviti na liste lijekova iz člana 38. stav 1. t. 2), 3) i 4) ovog zakona na
  posebno obrazložen prijedlog nadležne zdravstvene ustanove ili stručne komisije za lijekove, …".
* čl. 38 st. 5 and 7, čl. 39 st. 3: the director appoints the expert commissions for medicines; the
  Management Board, with the minister's consent and on the commission's proposal or opinion, decides on
  putting a new medicine on a list.
* čl. 39 st. 4: the Management Board prescribes by rulebook "postupak za stavljanje, promjenu statusa
  ili brisanje lijekova na liste lijekova i Program lijekova".

**The bylaw.** Правилник о поступку стављања, промјени статуса или брисању лијекова са листе лијекова
и програма лијекова (Službeni glasnik Republike Srpske 44/23, 98/26; čl. 4 as 98/26 čl. 1 replaced it;
adopted under ZZO čl. 39 st. 4):

* čl. 1: "листа лијекова" is defined as the "Листе лијекова који се издају на рецепт, Листе лијекова за
  амбуланте породичне медицине и домове здравља, Листе лијекова који се примјењују у болничкој
  здравственој заштити и Листе цитотоксичних, биолошких и пратећих лијекова".
* čl. 4 st. 3: "Изузетно од става 1. овог члана, нови лијек који је од изузетног значаја за здравље
  становништва може се ставити на листе лијекова на посебно образложен приједлог стручних комисија
  Фонда."

**The collision.** The Fund's expert commission makes a specially reasoned proposal to put a new
medicine, of exceptional importance for public health (as determined), on the List of prescription
medicines; the marketing-authorisation holder has made no proposal. The bylaw allows the Management
Board to put it on that list. The law allows a new medicine on a list only on the holder's proposal
(st. 1), on a health institution's proposal where no authorised medicine exists (st. 2), or, on an
expert commission's proposal, only on the lists of čl. 38 st. 1 t. 2–4 (st. 3): not the prescription
list. A bylaw against its law, neither yielding: genuine (`conflict`), on the determination of
exceptional importance; the law is applied (`law_prevails`).

**Readings.**

* čl. 40 st. 1 is read as naming who may propose a new medicine, and st. 2–3 ("Izuzetno od stava 1.")
  as the only exceptions: a new medicine is put on a list of čl. 38 only by one of these routes. The
  exception of st. 3 is limited in its own words to "liste lijekova iz člana 38. stav 1. t. 2), 3) i 4)",
  so the List of prescription medicines (t. 1) is open to a commission's proposal under none of them.
  That is the prohibition the law's norm encodes (`lawfulRoute`).
* "листе лијекова" in the bylaw's st. 3 is the defined term of its čl. 1, all four lists, the List of
  prescription medicines included.
* "stručne komisije za lijekove" (law) and "стручних комисија Фонда" (bylaw) are the same bodies, the
  expert commissions the Fund's director appoints (ZZO čl. 38 st. 5, Pravilnik čl. 5 st. 3).
* "od izuzetnog značaja za zdravlje stanovništva" is an `OpenTerm` decided by the Management Board on the
  commission's proposal; the bylaw's permission needs it, so the theorem takes its determination as a
  hypothesis. The law's prohibition does not depend on it (the prescription list is shut to the
  commission's route either way). "neophodan zbog zaštite zdravlja stanovništva" (st. 2) is a second
  `OpenTerm`; the witness is not a case of st. 2 (the proposer is a commission, not a health
  institution) whatever it is determined to be.
* "posebno obrazložen" (specially reasoned) is a fact about the proposal, encoded as a `Bool`.
* No clause of the law lets the bylaw open other lists, and neither claims priority: no
  `yields`/`overrides`. The bylaw is the later text (98/26 against 67/26), but *lex posterior* does not
  reach across ranks.
* Both govern together from 98/26's entry into force (published 20 October 2026, in force on the eighth
  day, its čl. 2); 67/26 entered into force earlier (eighth day after 21 July 2026). Not dated in Lean.
-/

namespace BihLaw.Findings.Bih0183CrossCheck

open BihLaw

/-- Who proposes putting a new medicine on a list. -/
inductive Proposer where
  | marketingAuthorisationHolder
  | healthInstitution
  | expertCommission
  deriving Repr, DecidableEq

/-- The four lists of ZZO čl. 38 st. 1 (Pravilnik čl. 1). -/
inductive MedList where
  /-- t. 1: List of prescription medicines -/
  | prescription
  /-- t. 2: List of medicines for family-medicine practices and health centres -/
  | familyMedicine
  /-- t. 3: List of medicines used in hospital care -/
  | hospital
  /-- t. 4: List of cytotoxic, biological and accompanying medicines -/
  | cytotoxicBiological
  deriving Repr, DecidableEq

/-- A proposal to put a new medicine on one of the lists. -/
structure Situation where
  /-- the medicine is new (not yet on the lists) -/
  newMedicine : Bool
  proposer : Proposer
  /-- the list the medicine is to be put on -/
  list : MedList
  /-- the proposal is specially reasoned ("posebno obrazložen") -/
  speciallyReasoned : Bool
  /-- there is no medicine with a marketing authorisation (ZZO čl. 40 st. 2) -/
  noAuthorisedMedicine : Bool
  deriving Repr, DecidableEq

/-- What the Management Board decides. -/
structure Conduct where
  putsOnList : Bool
  deriving Repr, DecidableEq

def zzoSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def pravSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку стављања, промјени статуса или брисању лијекова са листе лијекова и програма лијекова",
    gazette := "Službeni glasnik Republike Srpske 44/23, 98/26", article }

/-- "od izuzetnog značaja za zdravlje stanovništva" (ZZO čl. 40 st. 3, Pravilnik čl. 4 st. 3). -/
def exceptionalImportance : OpenTerm Situation :=
  { term := "od izuzetnog značaja za zdravlje stanovništva",
    source := pravSrc "čl. 4 st. 3",
    decidedBy := "the Management Board of the Fund, with the minister's consent, on the expert commission's proposal (ZZO čl. 38 st. 7, čl. 39 st. 3)",
    why := "neither text gives criteria for exceptional importance for public health" }

/-- "neophodan zbog zaštite zdravlja stanovništva" (ZZO čl. 40 st. 2). -/
def necessaryForPublicHealth : OpenTerm Situation :=
  { term := "neophodan zbog zaštite zdravlja stanovništva",
    source := zzoSrc "čl. 40 st. 2",
    decidedBy := "the Management Board of the Fund, with the minister's consent (ZZO čl. 39 st. 3)",
    why := "the law gives no criteria for necessity for the protection of public health" }

/-- The routes of ZZO čl. 40 st. 1–3 by which a new medicine may be put on a list. -/
def lawfulRoute (s : Situation) : Prop :=
  s.proposer = .marketingAuthorisationHolder ∨
  (s.proposer = .healthInstitution ∧ s.noAuthorisedMedicine = true ∧ necessaryForPublicHealth.Holds s) ∨
  ((s.proposer = .healthInstitution ∨ s.proposer = .expertCommission) ∧ s.list ≠ .prescription ∧
    s.speciallyReasoned = true ∧ exceptionalImportance.Holds s)

/-- ZZO čl. 40 st. 1–3, with čl. 38 st. 1. Condition: a proposal to put a new medicine "na liste lijekova
iz člana 38.". Duty: the medicine is put on the list only on a route of st. 1–3 (`lawfulRoute`): the
holder's proposal; "Izuzetno", a health institution's where "ne postoji lijek koji ima dozvolu … a kada
je neophodan"; or "Izuzetno", "na liste lijekova iz člana 38. stav 1. t. 2), 3) i 4)", on a "posebno
obrazložen prijedlog nadležne zdravstvene ustanove ili stručne komisije za lijekove" for a medicine "od
izuzetnog značaja". -/
def lawRoutes : Norm Situation Conduct :=
  { source := zzoSrc "čl. 40 st. 1; čl. 40 st. 2; čl. 40 st. 3",
    scope := fun s => s.newMedicine = true,
    deontic := .duty fun s c => c.putsOnList = true → lawfulRoute s }

/-- Pravilnik čl. 4 st. 3, with čl. 1. Conditions: "нови лијек који је од изузетног значаја за здравље
становништва", "на посебно образложен приједлог стручних комисија Фонда"; any of the "листе лијекова"
of čl. 1. Permission: it "може се ставити" on that list. -/
def bylawPermission : Norm Situation Conduct :=
  { source := pravSrc "čl. 4 st. 3; čl. 1",
    scope := fun s => s.newMedicine = true ∧ s.proposer = .expertCommission ∧
      s.speciallyReasoned = true ∧ exceptionalImportance.Holds s,
    deontic := .permission fun _ c => c.putsOnList = true }

/-- The witness: the expert commission's specially reasoned proposal to put a new medicine on the List
of prescription medicines (an authorised medicine exists; nothing turns on it). -/
def witness : Situation :=
  { newMedicine := true, proposer := .expertCommission, list := .prescription,
    speciallyReasoned := true, noAuthorisedMedicine := false }

/-- A bylaw against its law, neither yielding: not settled either way. -/
theorem unsettled : ¬ Settled bylawPermission lawRoutes ∧ ¬ Settled lawRoutes bylawPermission :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- No route of čl. 40 leads a commission's proposal onto the prescription list. -/
theorem no_lawful_route : ¬ lawfulRoute witness := by
  intro h
  rcases h with h | ⟨h, _⟩ | ⟨_, h, _⟩
  · cases h
  · cases h
  · exact h rfl

theorem collide (hd : Determined [exceptionalImportance] witness) :
    Collide bylawPermission lawRoutes witness :=
  ⟨Norm.applies_of_no_exceptions rfl
      ⟨rfl, rfl, rfl, hd exceptionalImportance (List.mem_singleton.2 rfl)⟩,
    Norm.applies_of_no_exceptions rfl rfl,
    ⟨⟨true⟩, rfl, fun h => no_lawful_route (h rfl)⟩⟩

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails (hd : Determined [exceptionalImportance] witness) :
    Prevails lawRoutes bylawPermission witness :=
  (superior_beats_posterior (a := lawRoutes) (b := bylawPermission) rfl (by decide)
    (fun h => h) (fun h => h) (collide hd).2.1 (collide hd).1).2

/-- The Fund's expert commission proposes, with special reasons, to put a new medicine of exceptional
importance for public health (as determined) on the List of prescription medicines. Pravilnik čl. 4
st. 3 allows it on every list; ZZO čl. 40 st. 3 allows a commission's proposal only for the lists of
čl. 38 st. 1 t. 2–4, and st. 1–2 give no other route, so putting it on the prescription list is
unlawful. -/
theorem conflict (hd : Determined [exceptionalImportance] witness) :
    GenuineConflict bylawPermission lawRoutes :=
  ⟨witness, collide hd, unsettled⟩

/-- Control: on the lists of čl. 38 st. 1 t. 2–4 the two agree; no collision. -/
theorem no_collision_other_lists (s : Situation) (hl : s.list ≠ .prescription) :
    ¬ Collide bylawPermission lawRoutes s := by
  intro ⟨⟨⟨_, hp, hr, he⟩, _⟩, _, c, _, hc⟩
  exact hc fun _ => Or.inr (Or.inr ⟨Or.inr hp, hl, hr, he⟩)

end BihLaw.Findings.Bih0183CrossCheck
