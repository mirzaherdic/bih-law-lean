import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-0156, cross-check (MH-478)

Second formalization, written without reading `BihLaw.Findings.Bih0156`, the finding's explanation or
its `FINDINGS.md` entry (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/pravilnik-o-uslovima-i-postupku-za-obezbjedjivanje-medicinske-rehabilitacije/` (69/24 as
amended by 53/26) and `corpus/rs/pravilnik-o-uslovima-i-postupku-za-obezbjedjivanje-medicinske-rehabilitacije-49-23/`,
and from the amending rulebook 53/26 itself (the Fund's PDF of the gazette pages, `meta.json`
`source_urls`, its čl. 5 and 6 read in its text layer).

**The two transitional articles.** Правилник о условима и поступку за обезбјеђивање медицинске
рехабилитације (Službeni glasnik Republike Srpske 69/24, 53/26):

* čl. 16 (69/24): "У поступцима по захтјевима за обезбјеђивање медицинске рехабилитације из средстава
  обавезног здравственог осигурања који су Фонду поднесени према приједлозима који су издати прије
  ступања на снагу овог правилника одлучиће се у складу са Правилником о условима и поступку за
  обезбјеђивање медицинске рехабилитације (“Службени гласник Републике Српске”, број 49/23)."
* čl. 16a (inserted by 53/26 čl. 5: "Послије члана 16. додаје се нови члан 16а, који гласи: …"): "У
  поступцима по захтјевима за обезбјеђивање медицинске рехабилитације из средстава обавезног
  здравственог осигурања који су Фонду поднесени према приједлозима који су издати прије ступања на
  снагу овог правилника, одлучиће се у складу са поступком прописаним Правилником о условима и
  поступку за обезбјеђивање медицинске рехабилитације (“Службени гласник Републике Српске”, број 69/24)."

The two sentences have the same conditions word for word; only the rule they send the decision to
differs: the whole of 49/23 (čl. 16), the procedure of 69/24 (čl. 16a).

**Reading of "овог правилника" in čl. 16a.** 53/26 does not enact čl. 16a as its own transitional
provision: its čl. 5 inserts it into the rulebook 69/24, after čl. 16. Read as part of the rulebook it
is written into (as čl. 16 next to it, which uses the same words), "прије ступања на снагу овог
правилника" is before 69/24 entered into force (14. 8. 2024), the same cut-off as čl. 16. This is the
literal reading, and the conflict rests on it (`Reading.inserted`). The other reading takes "овог
правилника" to mean the amending rulebook 53/26 (in force 20. 6. 2026), as a drafter might have meant
it for requests on proposals issued under 69/24's first annexes (`Reading.amending`). On that reading
čl. 16a reaches every proposal issued before 20. 6. 2026, čl. 16 only those issued before 14. 8. 2024,
so čl. 16 is strictly narrower, of the same act, and prevails by *lex specialis*: the collision is
settled (`settled_on_amending_reading`). The text, as inserted, says the first.

**Where the two procedures differ (the witness).** 16a sends the decision to "поступак прописан"
69/24; 16 to 49/23 as a whole, its procedure included. They collide only where the procedures give
different steps. One such case is the Fund's prior approval:

* 49/23 čl. 7 st. 1: for the diagnoses it lists ("G20, G35, G37.3, I60, …, M96.1 и J45") the doctor
  "даје приједлог за обезбјеђивање медицинске рехабилитације у специјализованој здравственој установи
  за медицинску рехабилитацију у Републици Српској … на обрасцу Приједлога"; st. 2 the insured files
  the request with the Fund; st. 4 "Утврђивање основаности приједлога … врши Комисија
  стручно-медицинских консултаната"; st. 6 "рјешење доноси руководилац територијално надлежне филијале
  Фонда". For other diagnoses (49/23 čl. 6 st. 1–2) the specialist's finding and the family doctor's
  referral suffice, without a Fund decision.
* 69/24 čl. 7 st. 1: the proposal on the form and the Fund's approval procedure (st. 3–7: request,
  Commission, rješenje of the head of the filijala) apply "Када је у складу са Листом из члана 4. став
  1. овог правилника прописано да је за обезбјеђивање медицинске рехабилитације потребно претходно
  одобрење Фонда"; otherwise čl. 6 st. 1–2 (finding, then "изабрани доктор медицине … издаје упутницу").
  The List's column "Претходно одобрење - Рјешење Фонда" says it.
* G20 (Mb Parkinson), first rehabilitation: listed in 49/23 čl. 7 st. 1; Prilog 1 (69/24) row "G20 | Mb
  Parkinson Паркинсонова болест", first rehabilitation, "Претходно одобрење - Рјешење Фонда": "НЕ" (the
  annex 53/26 put in its place says "НЕ" too, so the witness does not depend on which annex "69/24"
  names).

So for an adult's first rehabilitation for G20 in a specialised RS institution, 49/23 has the Fund's
Commission assess the proposal's merits and the head of the filijala decide by rješenje (approve or
refuse), while 69/24's procedure has no Fund decision at all: rehabilitation follows the specialist's
finding and the referral. Deciding the request on its merits by the Commission and a rješenje honours
16 and not 16a; not doing so honours 16a and not 16.

**Conduct, and what is not modelled.** The conduct is one yes/no: whether the Fund decides the request
on its merits through the Commission and a rješenje of the head of the filijala. Each duty's compliance
is stated only on the modelled branch (an adult, first rehabilitation, proposed for a specialised
institution in RS, not a direct transfer (čl. 5 of both), not an extension (49/23 čl. 10, 69/24 čl. 9),
not an exceptional proposal (49/23 čl. 15, 69/24 čl. 13)); elsewhere the formal duties ask nothing.
That can only hide a collision, never invent one, and it touches compliance only, so the two norms'
`scope`s (which *lex specialis* compares) are the articles' own conditions. Children (49/23 čl. 11–12,
69/24 čl. 10), Serbian institutions (čl. 8) and other providers (49/23 čl. 9, 69/24 čl. 3 t. 3) are
left out of the branch.

**Dates.** čl. 16 governs from 69/24's entry into force (published 6. 8. 2024, the gazette's act list
as recorded in the 49/23 `meta.json` `validity`; in force "осмог дана од дана објављивања", čl. 19:
14. 8. 2024); čl. 16a from 53/26's (published 12. 6. 2026, as recorded in the 69/24 `meta.json`; its
čl. 6 "Овај правилник ступа на снагу осмог дана од дана објављивања у “Службеном гласнику Републике
Српске”.": 20. 6. 2026). Neither is repealed (the 69/24 `meta.json` lists 53/26 as the only amending act).
The time that places a procedure under them is the day the Fund decides ("одлучиће се"). So the two
collide only in procedures decided on or after 20. 6. 2026 on proposals issued before 14. 8. 2024: a
request still undecided, or to be decided again (after a rješenje was annulled on appeal or in an
administrative dispute), almost two years on. Narrow, but real. Both norms are dated (`Norm.dated`).

**Priority.** One act (čl. 16a is consolidated into 69/24), so no *lex posterior* (docs/method.md);
one legal order and rank; equal conditions on the literal reading, so no *lex specialis*; neither
article says which prevails. Not settled (`unsettled_within_act`).
-/

namespace BihLaw.Findings.Bih0156CrossCheck

open BihLaw

/-- The Fund decides a request for medical rehabilitation. -/
structure Situation where
  /-- a request for medical rehabilitation paid from compulsory health insurance funds
  ("захтјевима за обезбјеђивање медицинске рехабилитације из средстава обавезног здравственог
  осигурања") -/
  rehabilitationRequest : Bool
  /-- filed with the Fund ("који су Фонду поднесени") on a proposal ("према приједлозима") -/
  filedWithFundOnProposal : Bool
  /-- the day the proposal was issued ("који су издати") -/
  proposalIssued : Date
  /-- the day the Fund decides the request ("одлучиће се") -/
  decidedOn : Date
  /-- the insured person is 18 or older -/
  adult : Bool
  /-- a first rehabilitation, not a renewal ("Прва рехабилитација", Prilog 1) -/
  firstRehabilitation : Bool
  /-- proposed for a specialised health institution for medical rehabilitation in RS (69/24 čl. 3 t. 1) -/
  specialisedInstitutionRS : Bool
  /-- a direct transfer after early rehabilitation (čl. 5 of both rulebooks) -/
  directTransfer : Bool
  /-- a proposal to extend a rehabilitation under way (49/23 čl. 10, 69/24 čl. 9) -/
  extension : Bool
  /-- an exceptional proposal: an indication off the List, or a child before the List's time limit
  (49/23 čl. 15, 69/24 čl. 13) -/
  exceptional : Bool
  /-- the diagnosis is one 49/23 čl. 7 st. 1 lists ("G20, G35, G37.3, I60, I61, I63, G81, G82, G83,
  G83.4, G54.2, G54.4, I70.2, I97.2, I97.8, Q82.0, M06.0, M07.1, M40, M50.0, M50.1, M50.2, M51.0, M51.1,
  M51.2, M96.1 и J45") -/
  listedIn49Art7 : Bool
  /-- the List of 69/24 (Prilog 1 (69/24)) says "ДА" under "Претходно одобрење - Рјешење Фонда" for this
  diagnosis and this (first or renewed) rehabilitation -/
  priorApprovalIn69List : Bool
  deriving Repr, DecidableEq

/-- The modelled branch: an adult's first rehabilitation proposed for a specialised institution in RS,
by the ordinary route (no direct transfer, extension or exceptional proposal). -/
def Situation.branch (s : Situation) : Bool :=
  s.adult && s.firstRehabilitation && s.specialisedInstitutionRS && !s.directTransfer &&
    !s.extension && !s.exceptional

/-- What the Fund does with the request. -/
structure Conduct where
  /-- it decides the request on its merits: the Commission of expert medical consultants assesses
  whether the proposal is founded and the head of the territorial filijala decides by rješenje
  (49/23 čl. 7 st. 4–6; 69/24 čl. 7 st. 5–7) -/
  meritsDecisionByCommission : Bool
  deriving Repr, DecidableEq

def act69 : String := "Правилник о условима и поступку за обезбјеђивање медицинске рехабилитације"

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := act69,
    gazette := "Službeni glasnik Republike Srpske 69/24, 53/26", article }

/-- 69/24 entered into force on 14. 8. 2024 (čl. 19). -/
def entry69 : Date := ⟨2024, 8, 14⟩

/-- 53/26 entered into force on 20. 6. 2026 (53/26 čl. 6). -/
def entry53 : Date := ⟨2026, 6, 20⟩

/-- The conditions both articles write: a request for medical rehabilitation from compulsory insurance
funds, filed with the Fund on a proposal issued before `cutoff` entered into force. -/
def transitionalScope (cutoff : Date) (s : Situation) : Prop :=
  s.rehabilitationRequest = true ∧ s.filedWithFundOnProposal = true ∧ s.proposalIssued < cutoff

/-- 69/24 čl. 16, with what 49/23 prescribes on the branch. Conditions: "У поступцима по захтјевима за
обезбјеђивање медицинске рехабилитације из средстава обавезног здравственог осигурања који су Фонду
поднесени према приједлозима који су издати прије ступања на снагу овог правилника" (69/24: 14. 8. 2024).
Duty: "одлучиће се у складу са Правилником … број 49/23". On the branch 49/23 has the Commission and a
rješenje decide exactly for the diagnoses its čl. 7 st. 1 lists (čl. 7 st. 2, 4, 6), and none for the
others (čl. 6 st. 1–2). -/
def art16 : Norm Situation Conduct :=
  { source := src "čl. 16 (with 49/23 čl. 6 st. 1–2, čl. 7 st. 1, 2, 4, 6)",
    scope := transitionalScope entry69,
    deontic := .duty fun s c => s.branch = true → c.meritsDecisionByCommission = s.listedIn49Art7 }

/-- Which rulebook "овог правилника" in čl. 16a names. -/
inductive Reading where
  /-- the rulebook čl. 16a is inserted into (69/24): the text as consolidated -/
  | inserted
  /-- the amending rulebook 53/26 that inserted it -/
  | amending
  deriving Repr, DecidableEq

def Reading.cutoff : Reading → Date
  | .inserted => entry69
  | .amending => entry53

/-- 69/24 čl. 16a (53/26 čl. 5), with what 69/24's procedure prescribes on the branch. Conditions: the
same words as čl. 16, "прије ступања на снагу овог правилника" read by `r`. Duty: "одлучиће се у складу
са поступком прописаним Правилником … број 69/24". On the branch 69/24 has the Commission and a rješenje
decide exactly where its List requires the Fund's prior approval (čl. 7 st. 1, 3, 5, 7: "Када је у
складу са Листом … прописано да је … потребно претходно одобрење Фонда"), and none otherwise (čl. 6
st. 1–2). -/
def art16a (r : Reading) : Norm Situation Conduct :=
  { source := src "čl. 16a (53/26 čl. 5; with 69/24 čl. 6 st. 1–2, čl. 7 st. 1, 3, 5, 7, Prilog 1 (69/24))",
    scope := transitionalScope r.cutoff,
    deontic := .duty fun s c =>
      s.branch = true → c.meritsDecisionByCommission = s.priorApprovalIn69List }

/-! ## Dates -/

/-- 69/24 (čl. 16 as enacted): published 6. 8. 2024, in force and applied from 14. 8. 2024. -/
def validity69 : Validity Situation :=
  { published := .known ⟨2024, 8, 6⟩
      (.gazette "69/24" "table of contents of Službeni glasnik Republike Srpske 69/24 on online.slglasnik.org ('069/2024 [06. август 2024.]'), as recorded in corpus/rs/pravilnik-o-uslovima-i-postupku-za-obezbjedjivanje-medicinske-rehabilitacije-49-23/meta.json (MH-447)"),
    inForce := .known entry69
      (.reckoned "published_plus_8: the publication day plus eight, the day of publication not counted" "čl. 19"
        "Овај правилник ступа на снагу осмог дана од дана објављивања у “Службеном гласнику Републике Српске”."),
    appliesFrom := .known entry69
      (.reckoned "from_in_force: no other day of application named" "čl. 19" "Овај правилник ступа на снагу"),
    ends := .unrepealed "the Fund's page and the act lists of Službeni glasnik Republike Srpske 2023–2026 list 53/26 as the only amending act (corpus meta.json, read 2026-12-16)" }

/-- 53/26 (čl. 16a): published 12. 6. 2026, in force and applied from 20. 6. 2026. -/
def validity53 : Validity Situation :=
  { published := .known ⟨2026, 6, 12⟩
      (.gazette "53/26" "Službeni glasnik Republike Srpske 53/26 of 12. 6. 2026, as recorded in corpus/rs/pravilnik-o-uslovima-i-postupku-za-obezbjedjivanje-medicinske-rehabilitacije/meta.json (MH-467)"),
    inForce := .known entry53
      (.reckoned "published_plus_8: the publication day plus eight, the day of publication not counted" "čl. 6 of 53/26"
        "Овај правилник ступа на снагу осмог дана од дана објављивања у “Службеном гласнику Републике Српске”."),
    appliesFrom := .known entry53
      (.reckoned "from_in_force: no other day of application named" "čl. 6 of 53/26" "Овај правилник ступа на снагу"),
    ends := .unrepealed "the Fund's page and the act lists of Službeni glasnik Republike Srpske 2023–2026 list no act amending 53/26 or čl. 16a (corpus meta.json, read 2026-12-16)" }

theorem entry69_reckoned : (⟨2024, 8, 6⟩ : Date).addDays 8 = entry69 := by decide
theorem entry53_reckoned : (⟨2026, 6, 12⟩ : Date).addDays 8 = entry53 := by decide

def τ16 : Temporal Situation :=
  { validity := validity69, source := src "čl. 19", time := fun s => s.decidedOn }

def τ16a : Temporal Situation :=
  { validity := validity53, source := src "čl. 16a; 53/26 čl. 6", time := fun s => s.decidedOn }

/-- čl. 16, governing from 14. 8. 2024. -/
def dated16 : Norm Situation Conduct := art16.dated τ16

/-- čl. 16a on reading `r`, governing from 20. 6. 2026. -/
def dated16a (r : Reading) : Norm Situation Conduct := (art16a r).dated τ16a

/-! ## The conflict -/

/-- The witness: an adult's request for a first rehabilitation for Parkinson's disease (G20) in a
specialised institution in RS, on a proposal issued on 1. 8. 2024 under 49/23 and filed with the Fund;
the Fund decides it on 1. 7. 2026 (after an earlier rješenje was annulled). -/
def witness : Situation :=
  { rehabilitationRequest := true, filedWithFundOnProposal := true,
    proposalIssued := ⟨2024, 8, 1⟩, decidedOn := ⟨2026, 7, 1⟩,
    adult := true, firstRehabilitation := true, specialisedInstitutionRS := true,
    directTransfer := false, extension := false, exceptional := false,
    listedIn49Art7 := true, priorApprovalIn69List := false }

theorem witness_dates_valid :
    witness.proposalIssued.Valid ∧ witness.decidedOn.Valid ∧ entry69.Valid ∧ entry53.Valid := by decide

theorem collide : Collide art16 (art16a .inserted) witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have e1 : c.meritsDecisionByCommission = true := h1 rfl
  have e2 : c.meritsDecisionByCommission = false := h2 rfl
  rw [e1] at e2
  cases e2

/-- On the literal reading the two articles have the same conditions, in one act, with no clause on
priority: not settled either way. -/
theorem unsettled : ¬ Settled art16 (art16a .inserted) ∧ ¬ Settled (art16a .inserted) art16 :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h)
    (fun _ h => h) (fun _ h => h)

theorem governs16 : τ16.Governs witness :=
  ⟨show entry69 ≤ witness.decidedOn by decide, Or.inl trivial⟩
theorem governs16a : τ16a.Governs witness :=
  ⟨show entry53 ≤ witness.decidedOn by decide, Or.inl trivial⟩

/-- An adult's request for a first rehabilitation for Parkinson's disease (G20) in a specialised
institution in RS, on a proposal issued on 1. 8. 2024 (before 69/24 entered into force) and filed with
the Fund, is decided on 1. 7. 2026, when both articles govern. čl. 16 sends it to 49/23, whose čl. 7
st. 1 lists G20, so the Fund's Commission must assess the proposal and the head of the filijala decide
by rješenje; čl. 16a, read as the rulebook it is inserted into, sends the same request to 69/24's
procedure, under which G20's first rehabilitation needs no prior approval of the Fund (Prilog 1 (69/24):
"НЕ"), so no Fund decision on the merits is taken (čl. 7 st. 1, čl. 6). No decision honours both. -/
theorem conflict : GenuineConflict dated16 (dated16a .inserted) :=
  ⟨witness, (genuineAt_dated _ _ _ _ witness).2 ⟨⟨collide, unsettled⟩, governs16, governs16a⟩⟩

/-! ## Controls -/

/-- Before 20. 6. 2026 čl. 16a does not govern, so no collision: the conflict needs a decision taken
after 53/26 entered into force. -/
theorem no_collision_before_53 (s : Situation) (r : Reading) (h : s.decidedOn < entry53) :
    ¬ Collide dated16 (dated16a r) s := by
  intro ⟨_, hb, _⟩
  have hg := (Norm.dated_applies.1 hb).2
  have : entry53 ≤ s.decidedOn := hg.1
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h this)

/-- Where 49/23's list and 69/24's List agree (G35 first rehabilitation: listed in 49/23 čl. 7 st. 1,
"ДА" in Prilog 1 (69/24)), the two procedures agree on this step and do not collide. -/
theorem no_collision_when_lists_agree (s : Situation) (r : Reading)
    (h : s.listedIn49Art7 = s.priorApprovalIn69List) : ¬ Collide art16 (art16a r) s := by
  intro ⟨_, _, hc⟩
  exact hc ⟨s.listedIn49Art7⟩ ⟨fun _ => rfl, fun _ => h⟩

/-- A proposal issued on or after 14. 8. 2024 is outside čl. 16. -/
theorem no_collision_late_proposal (s : Situation) (r : Reading) (h : entry69 ≤ s.proposalIssued) :
    ¬ Collide art16 (art16a r) s := by
  intro ⟨ha, _, _⟩
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le ha.1.2.2 h)

/-- On the other reading ("овог правилника" in čl. 16a = 53/26), čl. 16a covers every proposal issued
before 20. 6. 2026 and čl. 16 only those before 14. 8. 2024: čl. 16 is strictly narrower, in one act,
and prevails by *lex specialis*. The collision would be settled, so the finding rests on the literal
reading. -/
theorem settled_on_amending_reading : Settled dated16 (dated16a .amending) := by
  rw [dated16, dated16a, settled_dated]
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t ⟨h1, h2, h3⟩
    exact ⟨h1, h2, Nat.lt_trans h3 (by decide)⟩
  · refine ⟨{ witness with proposalIssued := ⟨2025, 1, 15⟩ }, ⟨rfl, rfl, by decide⟩, ?_⟩
    intro ⟨_, _, h⟩
    exact absurd h (by decide)

/-- On that reading there is no genuine conflict anywhere. -/
theorem not_genuine_on_amending_reading : ¬ GenuineConflict dated16 (dated16a .amending) :=
  fun ⟨_, hg⟩ => not_genuine_of_settled (Or.inl settled_on_amending_reading) hg

/-! ## Added after the comparison with `BihLaw.Findings.Bih0156` (MH-478)

The blind witness above (G20, first rehabilitation), like the first module's (I60 I61 I63 G81 G83, first
rehabilitation), reads 49/23 čl. 7 st. 1 as sending every rehabilitation for a listed diagnosis to the
Fund. The List of 49/23 (Prilog 1, in `corpus/` from MH-473, merged while this cross-check was open) writes
"доношење рјешења Фонда на основу приједлога Комисије стручно-медицинских консултаната" for both the first
rehabilitation and the renewal only in G35 and G54.2 G54.4; in the rows G20 and I60 I61 I63 G81 G82 G83 it
writes it for the renewal only ("Прва рехабилитација након болничког лијечења / постављања дијагнозе
Обнова рехабилитације … – доношење рјешења Фонда …"). On the List's reading a first rehabilitation for G20
or a stroke needs no Fund decision under 49/23 either, and both blind witnesses fall away
(`no_collision_first_G20_on_list_reading`).

This section proves the conflict on a witness the two readings of 49/23 agree on: a **renewal** for M40
(Hyperkyphosis). 49/23 čl. 7 st. 1 lists M40, and its List row M40 writes "Обнова рехабилитације по
потреби, зависно од функционалног статуса – доношење рјешења Фонда на основу приједлога Комисије
стручно-медицинских консултаната"; the List of 69/24 (Prilog 1 (69/24)) and that of 53/26 (Prilog 1) both
give M40's renewal ("по потреби, зависно од функционалног статуса") "НЕ" under "Претходно одобрење -
Рјешење Фонда". The 49/23 duty is now stated only where the article and the List agree (`RCase.agree49`),
so neither reading of 49/23 is assumed. The branch drops "first rehabilitation" and leaves out the
renewals both rulebooks route by referral in their own article (49/23 čl. 13, 69/24 čl. 11: Z89.1–Z89.8
and G82). M40's first rehabilitation is for children ("за дјецу до 18 година"); the witness is an adult's
renewal, so the children's articles (49/23 čl. 11–12, 69/24 čl. 10) stay out. -/

/-- A request with the two facts the renewal case needs. -/
structure RCase extends Situation where
  /-- a renewal 49/23 čl. 13 or 69/24 čl. 11 routes by referral (Z89.1–Z89.8, G82) -/
  referralRenewalArticle : Bool
  /-- the List of 49/23 (Prilog 1) writes "доношење рјешења Фонда …" for this diagnosis and this (first or
  renewed) rehabilitation -/
  fundDecisionIn49List : Bool
  deriving Repr

/-- The modelled branch, first rehabilitations and renewals alike. -/
def RCase.branch (c : RCase) : Bool :=
  c.adult && c.specialisedInstitutionRS && !c.directTransfer && !c.extension && !c.exceptional &&
    !c.referralRenewalArticle

/-- 49/23 čl. 7 st. 1 and its List say the same about a Fund decision for this case. -/
def RCase.agree49 (c : RCase) : Bool := c.listedIn49Art7 == c.fundDecisionIn49List

/-- 69/24 čl. 16, as `art16`, with 49/23's requirement stated only where its čl. 7 st. 1 and its List
agree (čl. 7 st. 1, 2, 4, 6; čl. 6 st. 1–2; Prilog 1). -/
def art16R : Norm RCase Conduct :=
  { source := src "čl. 16 (with 49/23 čl. 6 st. 1–2, čl. 7 st. 1, 2, 4, 6, Prilog 1)",
    scope := fun c => transitionalScope entry69 c.toSituation,
    deontic := .duty fun c m => c.branch = true → c.agree49 = true →
      m.meritsDecisionByCommission = c.listedIn49Art7 }

/-- 69/24 čl. 16a, as `art16a`, on the renewal branch too (čl. 7 st. 1, 3, 5, 7; čl. 6 st. 1–2;
Prilog 1 (69/24), first rehabilitation and renewal columns). -/
def art16aR (r : Reading) : Norm RCase Conduct :=
  { source := src "čl. 16a (53/26 čl. 5; with 69/24 čl. 6 st. 1–2, čl. 7 st. 1, 3, 5, 7, Prilog 1 (69/24))",
    scope := fun c => transitionalScope r.cutoff c.toSituation,
    deontic := .duty fun c m => c.branch = true → m.meritsDecisionByCommission = c.priorApprovalIn69List }

def τ16R : Temporal RCase :=
  { validity := { published := .known ⟨2024, 8, 6⟩ (.gazette "69/24" "as in validity69"),
                  inForce := .known entry69 (.reckoned "published_plus_8" "čl. 19"
                    "Овај правилник ступа на снагу осмог дана од дана објављивања у “Службеном гласнику Републике Српске”."),
                  appliesFrom := .known entry69 (.reckoned "from_in_force" "čl. 19" "Овај правилник ступа на снагу"),
                  ends := .unrepealed "as in validity69" },
    source := src "čl. 19", time := fun c => c.decidedOn }

def τ16aR : Temporal RCase :=
  { validity := { published := .known ⟨2026, 6, 12⟩ (.gazette "53/26" "as in validity53"),
                  inForce := .known entry53 (.reckoned "published_plus_8" "čl. 6 of 53/26"
                    "Овај правилник ступа на снагу осмог дана од дана објављивања у “Службеном гласнику Републике Српске”."),
                  appliesFrom := .known entry53 (.reckoned "from_in_force" "čl. 6 of 53/26" "Овај правилник ступа на снагу"),
                  ends := .unrepealed "as in validity53" },
    source := src "čl. 16a; 53/26 čl. 6", time := fun c => c.decidedOn }

/-- The renewal witness: an adult (who had a first rehabilitation for hyperkyphosis as a child) asks for a
renewal in a specialised institution in RS on a proposal issued on 1. 8. 2024 and filed with the Fund; the
Fund decides on 1. 7. 2026. M40 is in 49/23 čl. 7 st. 1, its List gives the renewal a Fund decision, and
the Lists of 69/24 and 53/26 say "НЕ". -/
def witnessRenewal : RCase :=
  { witness with firstRehabilitation := false, listedIn49Art7 := true, priorApprovalIn69List := false,
                 referralRenewalArticle := false, fundDecisionIn49List := true }

theorem collide_renewal : Collide art16R (art16aR .inserted) witnessRenewal := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, ?_⟩
  intro m ⟨h1, h2⟩
  have e1 : m.meritsDecisionByCommission = true := h1 rfl rfl
  have e2 : m.meritsDecisionByCommission = false := h2 rfl
  rw [e1] at e2
  cases e2

/-- An adult's renewal for hyperkyphosis (M40) on a proposal issued before 14. 8. 2024, decided on
1. 7. 2026: čl. 16 sends it to 49/23, whose čl. 7 st. 1 and List both have the Fund's Commission and a
rješenje decide it; čl. 16a, read as the rulebook it is inserted into, to 69/24's procedure, under which
the renewal needs no prior approval ("НЕ") and the chosen doctor refers. Same conditions, one act, no
priority clause, both governing on that day. -/
theorem conflict_renewal : GenuineConflict (art16R.dated τ16R) ((art16aR .inserted).dated τ16aR) :=
  ⟨witnessRenewal, (genuineAt_dated _ _ _ _ _).2
    ⟨⟨collide_renewal, unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h)
        (fun _ h => h) (fun _ h => h)⟩,
      ⟨show entry69 ≤ witnessRenewal.decidedOn by decide, Or.inl trivial⟩,
      ⟨show entry53 ≤ witnessRenewal.decidedOn by decide, Or.inl trivial⟩⟩⟩

/-- On the List's reading the blind witness falls away: for a first rehabilitation for G20 the List of
49/23 writes no Fund decision, its čl. 7 st. 1 lists G20, so they disagree and the formal 49/23 duty asks
nothing; deciding without the Commission honours both. -/
theorem no_collision_first_G20_on_list_reading (r : Reading) :
    ¬ Collide art16R (art16aR r)
      { witness with referralRenewalArticle := false, fundDecisionIn49List := false } := by
  intro ⟨_, _, hc⟩
  exact hc ⟨false⟩ ⟨fun _ h => absurd h (by decide), fun _ => rfl⟩

/-- On the other reading of čl. 16a the renewal collision is settled by *lex specialis* as well. -/
theorem settled_renewal_on_amending_reading : Settled (art16R.dated τ16R) ((art16aR .amending).dated τ16aR) := by
  rw [settled_dated]
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t ⟨h1, h2, h3⟩
    exact ⟨h1, h2, Nat.lt_trans h3 (by decide)⟩
  · refine ⟨{ witnessRenewal with proposalIssued := ⟨2025, 1, 15⟩ }, ⟨rfl, rfl, by decide⟩, ?_⟩
    intro ⟨_, _, h⟩
    exact absurd h (by decide)

end BihLaw.Findings.Bih0156CrossCheck
