import BihLaw.Defeasible

/-!
# BIH-0590, cross-check (MH-681)

Second, blind formalization of BIH-0590: an expected and foreseeable adverse event of a medical device
must be reported to the Agency by every legal and natural person who discovers or suspects it in its work
under the state Zakon o lijekovima i medicinskim sredstvima (Službeni glasnik BiH 58/08), čl. 72 st. 1,
applied to devices by čl. 121 st. 1, and need not be reported under the Pravilnik o praćenju neželjenih
pojava vezanih za medicinska sredstva (materiovigilansa, vigilansa medicinskih sredstava) (Službeni
glasnik BiH 58/12), čl. 10 st. 1 tač. e. Written from the claim and the articles in `corpus/` only, before
opening the first module or the finding's explanation.

## The law (58/08; no amendment found, not consolidated)

* čl. 72 st. 1: "Nosilac dozvole za stavljanje lijeka u promet, medicinsko osoblje, kao i svako pravno i
  fizičko lice koje pri svom radu otkrije neželjene efekte lijeka ili na njih posumnja, dužno je o tome
  izvijestiti Agenciju, koja vodi registar neželjenih efekata lijekova, analizira ih i na njih reagira, …"
* čl. 121 st. 1: "Odredbe člana 72. stav (1) ovog Zakona koje se odnose na farmakovigilancu na
  odgovarajući način primjenjuju se i na medicinska sredstva, odnosno postupak materiovigilance."
* čl. 121 st. 2: "Način i postupak obavještavanja o neželjenim pojavama prilikom korištenja medicinskih
  sredstava, načini reagiranja na njih, obaveze medicinskog osoblja, dobavljača i način organizacije
  sistema praćenja neželjenih pojava … propisuje Stručno vijeće, na prijedlog direktora Agencije."

Applied "na odgovarajući način" to devices, čl. 72 st. 1 reads: every legal and natural person who in its
work discovers or suspects an undesired effect of a medical device must report it to the Agency. The
adaptation replaces the medicine by the device and the pharmacovigilance register by materiovigilance; it
does not narrow which undesired effects must be reported (čl. 72 st. 1 has no threshold: "neželjene
efekte", and the law's čl. 2 tač. vv defines an adverse reaction to a medicine as "svaka neželjena reakcija
… koja se može pojaviti kod propisane upotrebe lijeka", the expected ones included). čl. 121 st. 2
delegates the manner and procedure of notification ("način i postupak obavještavanja"), the ways of
reacting and the organisation of the system, not which events need not be reported at all.

## The rulebook (58/12, adopted under čl. 121 of the law; no amendment, not consolidated)

* čl. 4 tač. 2: "Neželjena pojava vezana uz medicinsko sredstvo je svako nepravilno djelovanje (gubitak
  vrijednosti svojstava, izostanak ili smanjenje efikasnosti medicinskog sredstva u medicinskom ili
  tehničkom smislu ili drugo neželjeno djelovanje medicinskog sredstva), kao i svaka netačnost u
  označavanju ili uputstvu za upotrebu koja bi mogla prouzrokovati ili je već prouzrokovala smrt, ozbiljno
  pogoršanje zdravstvenog stanja bolesnika, korisnika ili trećih osoba."
* čl. 10 st. 1: "Neželjene pojave koje nije potrebno prijavljivati su: … e) očekivane i predvidljive
  neželjene pojave, ako su: 1) jasno navedene u označavanju proizvoda; 2) klinički dobro poznate kao
  očekivane uz određenu kvalitativnu i kvantitativnu predvidljivost kad se proizvod koristi i radi kako je
  predviđeno; 3) dokumentirane u tehničkoj dokumentaciji, uz odgovarajuću procjenu rizika; 4) klinički
  prihvatljivi u smislu koristi za pojedinačnog pacijenta;"
* čl. 10 st. 2: "Proizvođač u slučajevima neželjenih pojava navedenih pod tačkama od b) do e) ovog člana
  treba uključiti kliničkog stručnjaka prilikom donošenja odluke u odnosu na navedene kriterije."

**Conditions of tač. e, as encoded.** An adverse event in the sense of čl. 4 tač. 2 (an undesired action
of the device, or an inaccuracy in labelling or instructions, that could cause or caused death or a
serious deterioration of health); expected and foreseeable, which "ako su" spells out as items 1) to 4);
and all four of 1) to 4), read as cumulative
(the list has no 'ili', and "ako su" introduces conditions of one exemption; the cumulative reading is the
narrower one, and the witness meets all four, so the alternative reading only widens the exemption).
Addressee: the manufacturer. čl. 10 sits in part II, "ULOGA PROIZVOĐAČA U SISTEMU MATERIOVIGILANSE", and
its st. 2 speaks to the manufacturer; whether it also frees other participants (health workers, traders,
whom čl. 33 st. 1 orders to report any adverse event within 24 hours) is left open: the witness is a
manufacturer, which the law's "svako pravno … lice" reaches. Items 1) and 3) are facts (the labelling,
the technical file); items 2) and 4) are clinical judgements, `OpenTerm`s, and the conflict theorem takes
them as determined. (The blind version, commit d405d4bf, wrote the lead-in "očekivane i predvidljive" and
all four items as `Bool` fields the witness set to `true`; after the comparison with the first module,
items 2) and 4) were made open terms, as `formalizing.md` requires, and the lead-in is read through the
items. Nothing else changed.) The clinical expert of st. 2 is a step of the
manufacturer's decision, not a condition of the exemption; the witness may meet it. On or after the
rulebook's entry into force (čl. 37: the eighth day after publication on 30. 7. 2012, i.e. 7. 8. 2012).

**Conditions of the law, as encoded.** An undesired effect of a medical device; discovered or suspected;
by a legal or natural person in the course of its work ("pri svom radu"); on or after 29. 7. 2008
(čl. 142). Compliant: the report to the Agency.

**Doubt.** "na odgovarajući način" could be read as letting the device rules adapt the duty's reach to
devices, and the rulebook's thresholds (čl. 5, čl. 10 to 13) as that adaptation, made by the body čl. 121
st. 2 names. The words of čl. 121 st. 2 ("način i postupak obavještavanja") are about how to report, not
whether, and čl. 121 st. 1 carries the duty of čl. 72 st. 1 over whole; the module takes that reading.

## Priority

Law (rank law) against bylaw (rank bylaw) of one legal order, neither yielding: specialis and posterior do
not reach across ranks, only superior decides it (the law prevails), so the conflict is genuine and the
rulebook unlawful where it frees the manufacturer from the report (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih0590CrossCheck

open BihLaw

/-- Who discovers the event. -/
inductive Person where
  | manufacturer
  | healthWorker
  | trader
  | user
  | other
  deriving DecidableEq, Repr

/-- An adverse event of a medical device, as someone comes to know of it. -/
structure Situation where
  /-- the date, `YYYYMMDD` -/
  date : Nat
  /-- the product is a medical device (law čl. 96) -/
  medicalDevice : Bool
  /-- an undesired effect of the device: malfunction, loss or lack of efficacy, or other undesired
  action (law čl. 72 st. 1 "neželjene efekte" via čl. 121 st. 1; rulebook čl. 4 tač. 2) -/
  undesiredEffect : Bool
  /-- an inaccuracy in the labelling or the instructions for use (rulebook čl. 4 tač. 2) -/
  labellingInaccuracy : Bool
  /-- it could cause or caused death or a serious deterioration of health (rulebook čl. 4 tač. 2) -/
  seriousPotential : Bool
  /-- who discovers or suspects it -/
  person : Person
  /-- it is discovered or suspected (law čl. 72 st. 1 "otkrije … ili na njih posumnja") -/
  discoveredOrSuspected : Bool
  /-- in the course of the person's work (law čl. 72 st. 1 "pri svom radu") -/
  inWork : Bool
  /-- 1) clearly stated in the product's labelling -/
  statedInLabelling : Bool
  /-- 3) documented in the technical documentation with a risk assessment -/
  documentedInTechFile : Bool

/-- What is done: the event is reported to the Agency or not. -/
structure Conduct where
  reports : Bool

def zakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o lijekovima i medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 58/08", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva (materiovigilansa, vigilansa medicinskih sredstava)",
    gazette := "Službeni glasnik BiH 58/12", article }

/-- Rulebook čl. 10 st. 1 tač. e item 2. -/
def clinicallyWellKnown : OpenTerm Situation :=
  { term := "klinički dobro poznate kao očekivane uz određenu kvalitativnu i kvantitativnu predvidljivost kad se proizvod koristi i radi kako je predviđeno"
    source := pravilnik "čl. 10 st. 1 tač. e"
    decidedBy := "the manufacturer with a clinical expert (čl. 10 st. 2), under the Agency's supervision"
    why := "whether an event is clinically well known as expected, with some predictability, is a clinical judgement" }

/-- Rulebook čl. 10 st. 1 tač. e item 4. -/
def clinicallyAcceptable : OpenTerm Situation :=
  { term := "klinički prihvatljivi u smislu koristi za pojedinačnog pacijenta"
    source := pravilnik "čl. 10 st. 1 tač. e"
    decidedBy := "the manufacturer with a clinical expert (čl. 10 st. 2), under the Agency's supervision"
    why := "whether an event is clinically acceptable against the benefit to the patient is a clinical judgement" }

/-- Law čl. 72 st. 1 with čl. 121 st. 1: "… svako pravno i fizičko lice koje pri svom radu otkrije
neželjene efekte lijeka ili na njih posumnja, dužno je o tome izvijestiti Agenciju …", applied "na
odgovarajući način" to medical devices. Conditions: an undesired effect of a medical device, discovered or
suspected by a person in its work, on or after 29. 7. 2008. Any legal or natural person. Compliant: the
report. -/
def lawDuty : Norm Situation Conduct :=
  { source := zakon "čl. 72 st. 1 (with čl. 121 st. 1)"
    enacted := 20080729
    scope := fun s => 20080729 ≤ s.date ∧ s.medicalDevice = true ∧ s.undesiredEffect = true ∧
      s.discoveredOrSuspected = true ∧ s.inWork = true
    deontic := .duty fun _ c => c.reports = true }

/-- Rulebook čl. 10 st. 1 tač. e with čl. 4 tač. 2: "Neželjene pojave koje nije potrebno prijavljivati su:
… e) očekivane i predvidljive neželjene pojave, ako su: 1) …; 2) …; 3) …; 4) …". Conditions: an adverse
event of čl. 4 tač. 2 (undesired action or labelling inaccuracy, with the potential for death or serious
deterioration), meeting 1) to 4) (2 and 4 open terms), the manufacturer, on or after 7. 8. 2012.
Allowed: not reporting. -/
def rulebookExemption : Norm Situation Conduct :=
  { source := pravilnik "čl. 10 st. 1 tač. e (with čl. 4 tač. 2)"
    enacted := 20120807
    scope := fun s => 20120807 ≤ s.date ∧ s.medicalDevice = true ∧
      (s.undesiredEffect = true ∨ s.labellingInaccuracy = true) ∧ s.seriousPotential = true ∧
      s.person = .manufacturer ∧ s.statedInLabelling = true ∧ clinicallyWellKnown.Holds s ∧
      s.documentedInTechFile = true ∧ clinicallyAcceptable.Holds s
    deontic := .permission fun _ c => c.reports = false }

/-- The witness: on 1. 6. 2015 a manufacturer learns, in its work, that its device caused in a patient a
serious deterioration of health that is a known side effect of the device: clearly stated in the
labelling and documented with a risk assessment in the technical file; if it is clinically well known as
expected and clinically acceptable for the patient (items 2 and 4, open terms taken as a hypothesis), the rulebook frees the
manufacturer from reporting it (čl. 10 st. 1 tač. e); the law obliges every legal person that discovers an
undesired effect of a device in its work to report it (čl. 72 st. 1 with čl. 121 st. 1). -/
def witness : Situation :=
  { date := 20150601, medicalDevice := true, undesiredEffect := true, labellingInaccuracy := false,
    seriousPotential := true, person := .manufacturer, discoveredOrSuspected := true, inWork := true,
    statedInLabelling := true, documentedInTechFile := true }

theorem collide (hdet : Determined [clinicallyWellKnown, clinicallyAcceptable] witness) :
    Collide rulebookExemption lawDuty witness := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨⟨false⟩, rfl, ?_⟩⟩
  · exact ⟨by decide, rfl, Or.inl rfl, rfl, rfl, rfl, hdet _ (by simp), rfl, hdet _ (by simp)⟩
  · intro e he; cases he
  · exact ⟨by decide, rfl, rfl, rfl, rfl⟩
  · intro e he; cases he
  · simp [lawDuty]

/-- A bylaw against its law, neither yielding: no reconciling rule decides it. -/
theorem conflict (hdet : Determined [clinicallyWellKnown, clinicallyAcceptable] witness) :
    GenuineConflict rulebookExemption lawDuty :=
  ⟨witness, collide hdet, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Wherever the exemption frees a manufacturer from reporting an undesired action of the device that it
discovered in its work, the law obliges it to report. -/
theorem law_applies_on_exemption (s : Situation) (h : rulebookExemption.applies s)
    (he : s.undesiredEffect = true) (hd : s.discoveredOrSuspected = true) (hw : s.inWork = true) :
    lawDuty.applies s := by
  obtain ⟨⟨hdate, hm, _⟩, _⟩ := h
  exact ⟨⟨Nat.le_trans (by decide) hdate, hm, he, hd, hw⟩, by intro e he; cases he⟩

end BihLaw.Findings.Bih0590CrossCheck
