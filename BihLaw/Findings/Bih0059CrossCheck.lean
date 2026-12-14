import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0059, cross-check (MH-281)

Second formalization, written without reading `BihLaw.Findings.Bih0059` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/rs/`.

**The law.** Zakon o radu of Republika Srpska (Službeni glasnik Republike Srpske 1/16, 66/18, 91/21
(odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26), čl. 67:

* st. 4: "Poslodavac je dužan da izvrši raspored radnog vremena radnika najmanje za 30 narednih dana
  i da to oglasi na način koji je pristupačan svim radnicima, kao i da vodi dnevnu evidenciju o
  prisustvu radnika na radu."
* st. 5: "U evidenciji iz stava 4. ovog člana poslodavac je dužan da navede vrijeme početka i
  završetka dnevnog rada radnika."
* st. 8: "Bliže uređenje načina vođenja evidencije o prisustvu radnika na radu, pravilnikom će
  propisati ministar."

St. 4–5 speak of every worker ("radnika"): čl. 2 st. 1 (all workers working in Republika Srpska) and
čl. 5 (radnik, poslodavac). Workers with a contract for work outside the employer's premises (čl. 44:
"rad na daljinu i rad od kuće") and domestic staff (čl. 46) are workers in an employment relationship
like any other; no article of the law exempts them from čl. 67 st. 4–5. Scope clause: čl. 1 st. 1
"ako posebnim zakonima nije drugačije određeno", a `yields` to other laws.

**The pravilnik.** Правилник о вођењу евиденција о присуству радника на раду (Službeni glasnik
Republike Srpske 40/16; the minister under čl. 67 st. 8):

* čl. 3 st. 1: the record "обавезно садржи" among others "4) вријеме проведено на раду: 1. почетак
  рада - сат и минут, 2. вријеме завршетка рада - сат и минут, …"
* čl. 6 st. 1: "Ако посебним прописом, колективним уговором или уговором о раду није друкчије уређено,
  послодавац води податке о радном времену потребне за остваривање права из радног односа и за раднике
  са којима има закључене уговоре о раду за обављање послова ван просторија послодавца или уговоре о
  раду кућног помоћног особља."
* čl. 7: "Евиденција о присуству радника на раду за раднике из члана 6. мора да садржи најмање
  сљедеће податке: 1) име и презиме радника; 2) датум у мјесецу; 3) укупно дневно радно вријеме;
  4) вријеме теренског рада; 5) вријеме приправности; 6) вријеме одсуства радника са рада: …"
* čl. 5 st. 2: the record is kept "уредно, разумљиво и ажурно на завршетку радног дана радника" (daily).

**The collision.** An employer in Republika Srpska has a worker on a contract for work from home
(čl. 44), and no special regulation, collective agreement or contract of employment provides
otherwise. The employer keeps for him, each working day, a record with his name, the date, his total
daily working time and the other data of čl. 7, but not the hour he started and finished. The pravilnik
(čl. 7, "најмање") accepts that record; the law (čl. 67 st. 5) requires the start and end of daily work
in it (`conflict`). A bylaw against the law it implements, neither yielding: no reconciling rule decides
it; `superior` makes the law prevail.

**Readings.**

* "најмање сљедеће податке" is a minimum: a record with those data meets čl. 7. Čl. 7 is the pravilnik's
  special rule for the workers of čl. 6, set against the general list of čl. 3 that holds start and end;
  so for these workers the pravilnik does not require start and end.
* "Ако посебним прописом … није друкчије уређено" is read as a `yields` to special regulations other
  than the Zakon o радu itself, whose implementing bylaw this is, and as an exception where a collective
  agreement or contract of employment provides otherwise (they are not norms of this model). If the Zakon
  o radu counted as such a "посебни пропис", the pravilnik would yield to its čl. 67 st. 5 and the
  collision would be settled (`settled_if_law_is_special_regulation`); but the law requires start and end
  for every worker, so čl. 6–7 would then never govern anything, and the parent law is not "special"
  against its own bylaw. The finding rests on the first reading.
* The conduct is the content of the daily record; only the data the two articles name are modelled.
-/

namespace BihLaw.Findings.Bih0059CrossCheck

open BihLaw

/-- How the worker works (Zakon o radu čl. 44, 46). -/
inductive WorkKind where
  | onPremises
  /-- čl. 44: work outside the employer's premises (rad na daljinu, rad od kuće). -/
  | outsidePremises
  /-- čl. 46: domestic staff (kućno pomoćno osoblje). -/
  | domestic
  deriving Repr, DecidableEq

/-- A worker for whom the employer keeps an attendance record.

* `inRS`: works on the territory of Republika Srpska (čl. 2 st. 1).
* `kind`: the kind of contract.
* `agreementOtherwise`: a collective agreement or the contract of employment provides otherwise
  (pravilnik čl. 6 st. 1).
* `specialLawOtherwise`: a special law provides otherwise (Zakon o radu čl. 1 st. 1). -/
structure Worker where
  inRS : Bool
  kind : WorkKind
  agreementOtherwise : Bool
  specialLawOtherwise : Bool
  deriving Repr, DecidableEq

/-- The record the employer keeps for the worker. -/
structure Record where
  daily : Bool
  nameAndDate : Bool
  totalDailyTime : Bool
  startAndEnd : Bool
  otherDataOfArt7 : Bool
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o radu",
    gazette := "Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26",
    article }

def pravSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о вођењу евиденција о присуству радника на раду",
    gazette := "Službeni glasnik Republike Srpske 40/16",
    article }

/-- Zakon o radu čl. 1 st. 1: "ako posebnim zakonima nije drugačije određeno". -/
def specialLaw : Exception Worker :=
  { source := lawSrc "čl. 1 st. 1", holds := fun w => w.specialLawOtherwise = true }

/-- Zakon o radu čl. 67 st. 4–5. Conditions: a worker working in Republika Srpska (čl. 2 st. 1), unless
a special law provides otherwise. Duty: a "dnevnu evidenciju o prisustvu radnika na radu" in which the
employer "navede vrijeme početka i završetka dnevnog rada radnika". -/
def startEndRecord : Norm Worker Record :=
  { source := lawSrc "čl. 67 st. 4-5",
    scope := fun w => w.inRS = true,
    exceptions := [specialLaw],
    yields := fun src => src.rank = .law ∧ src.act ≠ "Zakon o radu",
    deontic := .duty fun _ r => r.daily = true ∧ r.startAndEnd = true }

/-- Pravilnik čl. 6 st. 1: "Ако … колективним уговором или уговором о раду није друкчије уређено". -/
def agreementOtherwise : Exception Worker :=
  { source := pravSrc "čl. 6 st. 1", holds := fun w => w.agreementOtherwise = true }

/-- Pravilnik čl. 6 st. 1 and čl. 7 (with čl. 5 st. 2). Conditions: a worker with a contract for work
outside the employer's premises or for domestic staff, working in Republika Srpska; unless a collective
agreement or contract provides otherwise. Permission: a daily record that holds "најмање" name, date,
"укупно дневно радно вријеме" and the other data of čl. 7. Yields to special regulations ("посебним
прописом") other than the Zakon o radu. -/
def totalOnlyRecord : Norm Worker Record :=
  { source := pravSrc "čl. 6 st. 1, čl. 7",
    scope := fun w => w.inRS = true ∧ (w.kind = .outsidePremises ∨ w.kind = .domestic),
    exceptions := [agreementOtherwise],
    yields := fun src => src.act ≠ "Zakon o radu" ∧
      src.act ≠ "Правилник о вођењу евиденција о присуству радника на раду",
    deontic := .permission fun _ r =>
      r.daily = true ∧ r.nameAndDate = true ∧ r.totalDailyTime = true ∧ r.otherDataOfArt7 = true }

/-- The witness: a worker in Republika Srpska working from home (čl. 44), no special law, collective
agreement or contract providing otherwise. -/
def witness : Worker :=
  { inRS := true, kind := .outsidePremises, agreementOtherwise := false, specialLawOtherwise := false }

/-- The record kept: daily, with name, date, total daily time and the other data of čl. 7, without
start and end. -/
def totalOnly : Record :=
  { daily := true, nameAndDate := true, totalDailyTime := true, startAndEnd := false,
    otherDataOfArt7 := true }

theorem collide : Collide totalOnlyRecord startEndRecord witness := by
  refine ⟨⟨⟨rfl, Or.inl rfl⟩, ?_⟩, ⟨rfl, ?_⟩, totalOnly, ⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  · intro e he
    simp [totalOnlyRecord] at he
    subst he
    simp [agreementOtherwise, witness]
  · intro e he
    simp [startEndRecord] at he
    subst he
    simp [specialLaw, witness]
  · show ¬ (totalOnly.daily = true ∧ totalOnly.startAndEnd = true)
    decide

/-- A bylaw against its law; neither yields to the other's act: not settled either way. -/
theorem unsettled : ¬ Settled totalOnlyRecord startEndRecord ∧ ¬ Settled startEndRecord totalOnlyRecord :=
  unsettled_of_rank_ne (by decide)
    (fun h => h.1 rfl)
    (fun h => by
      have : (pravSrc "čl. 6 st. 1, čl. 7").rank = .law := h.1
      cases this)

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails startEndRecord totalOnlyRecord witness :=
  (superior_beats_posterior (a := startEndRecord) (b := totalOnlyRecord) rfl (by decide)
    (fun h => by
      have : (pravSrc "čl. 6 st. 1, čl. 7").rank = .law := h.1
      cases this)
    (fun h => h) collide.2.1 collide.1).2

/-- The other reading: the pravilnik yields to every other regulation, the Zakon o radu included. -/
def totalOnlyYieldingToLaw : Norm Worker Record :=
  { totalOnlyRecord with
    yields := fun src => src.act ≠ "Правилник о вођењу евиденција о присуству радника на раду" }

/-- Under that reading the law is settled over the pravilnik (an express rule, nothing pointing back),
so the collision would be no defect. -/
theorem settled_if_law_is_special_regulation : Settled startEndRecord totalOnlyYieldingToLaw := by
  have hrank : ¬ SameRank totalOnlyYieldingToLaw startEndRecord := fun h => by
    cases (h : Rank.bylaw = Rank.law)
  have hy : totalOnlyYieldingToLaw.yields startEndRecord.source := by
    show "Zakon o radu" ≠ "Правилник о вођењу евиденција о присуству радника на раду"
    decide
  refine ⟨⟨.express, rfl, Or.inl hy⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hrank hp.2.1
  | posterior => exact hrank hp.2.1
  | express =>
    cases hp with
    | inl h =>
      have : (pravSrc "čl. 6 st. 1, čl. 7").rank = .law := h.1
      cases this
    | inr h => exact hrank h.2.2
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨hj, _, _⟩ | h
    · exact absurd (h : Rank.law.level < Rank.bylaw.level) (by decide)
    · cases hj
    · exact h

/-- A home worker's daily record with total daily working time but no start and end: enough under the
pravilnik's čl. 6–7, short of the law's čl. 67 st. 5. -/
theorem conflict : GenuineConflict totalOnlyRecord startEndRecord :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0059CrossCheck
