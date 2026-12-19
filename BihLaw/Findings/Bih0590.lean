import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0590: expected and foreseeable adverse events of medical devices: to be reported to the Agency under the state Zakon o lijekovima i medicinskim sredstvima (čl. 72 st. 1, applied to devices by čl. 121 st. 1), not to be reported under the Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva (čl. 10 st. 1 tač. e)

Formalized in MH-678. Zakon o lijekovima i medicinskim sredstvima (Službeni glasnik BiH 58/08; no amending act found,
`meta.json`) and the Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva (materiovigilansa,
vigilansa medicinskih sredstava) (Službeni glasnik BiH 58/12; no amending act found; in force from 7. 8. 2012, čl. 37),
adopted by the Agency's Expert Council "Na osnovu člana 121." of the law.

Law čl. 72 st. 1: "Nosilac dozvole za stavljanje lijeka u promet, medicinsko osoblje, kao i svako pravno i fizičko lice
koje pri svom radu otkrije neželjene efekte lijeka ili na njih posumnja, dužno je o tome izvijestiti Agenciju, koja
vodi registar neželjenih efekata lijekova, analizira ih i na njih reagira …". čl. 121 st. 1: "Odredbe člana 72. stav
(1) ovog Zakona koje se odnose na farmakovigilancu na odgovarajući način primjenjuju se i na medicinska sredstva,
odnosno postupak materiovigilance." St. 2 (the delegation): "Način i postupak obavještavanja o neželjenim pojavama
prilikom korištenja medicinskih sredstava, načini reagiranja na njih, obaveze medicinskog osoblja, dobavljača i način
organizacije sistema … materiovigilance propisuje Stručno vijeće, na prijedlog direktora Agencije." čl. 133 st. 1
tač. b fines a legal person that "propusti izvijestiti Agenciju o neželjenim efektima lijeka, odnosno medicinskog
sredstva ili sumnji na njih (član 72. stav (1))".

Rulebook čl. 4 tač. 2: "Neželjena pojava vezana uz medicinsko sredstvo je svako nepravilno djelovanje (gubitak
vrijednosti svojstava, izostanak ili smanjenje efikasnosti medicinskog sredstva u medicinskom ili tehničkom smislu ili
drugo neželjeno djelovanje medicinskog sredstva), kao i svaka netačnost u označavanju ili uputstvu za upotrebu koja
bi mogla prouzrokovati ili je već prouzrokovala smrt, ozbiljno pogoršanje zdravstvenog stanja bolesnika, korisnika
ili trećih osoba." čl. 10 st. 1: "Neželjene pojave koje nije potrebno prijavljivati su: … e) očekivane i predvidljive
neželjene pojave, ako su: 1) jasno navedene u označavanju proizvoda; 2) klinički dobro poznate kao očekivane uz
određenu kvalitativnu i kvantitativnu predvidljivost kad se proizvod koristi i radi kako je predviđeno; 3)
dokumentirane u tehničkoj dokumentaciji, uz odgovarajuću procjenu rizika; 4) klinički prihvatljivi u smislu koristi
za pojedinačnog pacijenta;" St. 2: "Proizvođač u slučajevima neželjenih pojava navedenih pod tačkama od b) do e) ovog
člana treba uključiti kliničkog stručnjaka prilikom donošenja odluke u odnosu na navedene kriterije."

Modelling choices.
* Situation: an adverse event with a medical device that its manufacturer learns of; the manufacturer is the one
  person both rules reach (čl. 10 stands in Chapter II, 'ULOGA PROIZVOĐAČA U SISTEMU MATERIOVIGILANSE'; the law's
  "svako pravno … lice koje pri svom radu otkrije"), so it is fixed in the situation type, for both norms alike.
  Fields: whether the manufacturer discovered or suspected the event in its work; whether it is an adverse event of
  the device (čl. 4 tač. 2), read as an adverse effect of the device in the law's sense ("neželjene efekte",
  undefined in the law; čl. 121 st. 2 speaks of "neželjenim pojavama"); items 1 and 3 of tač. e (facts of the
  labelling and the technical file); whether a clinical expert took part in the decision (st. 2). Conduct: whether the
  event is reported to the Agency.
* Items 2 and 4 of tač. e are clinical judgements: open terms (`clinicallyKnown`, `clinicallyAcceptable`). The lead-in
  "očekivane i predvidljive" is what items 1–4 spell out ("ako su"); it is read with item 2. The four items are read
  together ('ako su: 1) …; 4) …', a list of conditions), and st. 2 as a further condition, both narrowing the release
  (safe side).
* The law's duty is applied as written; "na odgovarajući način" (čl. 121 st. 1) is read as adapting the duty to
  devices (adverse events of devices instead of effects of medicines), not as leave to carve exceptions out of it.
* State bylaw against the state law, neither yields (čl. 121 st. 2 delegates the "način i postupak" of reporting, not
  whether to report): `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0590

open BihLaw

/-- An adverse event with a medical device that its manufacturer learns of. -/
structure Event where
  /-- The manufacturer discovered the event, or suspected it, in its work (law čl. 72 st. 1 "pri svom radu otkrije …
  ili na njih posumnja"). -/
  discoveredInWork : Bool
  /-- The event is an adverse event of the device (rulebook čl. 4 tač. 2), an adverse effect of the device in the
  law's sense (čl. 72 st. 1 with čl. 121 st. 1). -/
  adverseEvent : Bool
  /-- tač. e item 1: clearly stated in the device's labelling. -/
  inLabelling : Bool
  /-- tač. e item 3: documented in the technical documentation with a risk assessment. -/
  inTechnicalFile : Bool
  /-- čl. 10 st. 2: a clinical expert took part in the decision. -/
  clinicalExpert : Bool
  deriving Repr

/-- Whether the event is reported to the Agency. -/
structure Conduct where
  reported : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o lijekovima i medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 58/08", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva (materiovigilansa, vigilansa medicinskih sredstava)",
    gazette := "Službeni glasnik BiH 58/12", article }

/-- Rulebook čl. 10 st. 1 tač. e item 2. -/
def clinicallyKnown : OpenTerm Event :=
  { term := "klinički dobro poznate kao očekivane uz određenu kvalitativnu i kvantitativnu predvidljivost kad se proizvod koristi i radi kako je predviđeno"
    source := rulebookSrc "čl. 10 st. 1 tač. e"
    decidedBy := "the manufacturer with a clinical expert (čl. 10 st. 2), under the Agency's supervision"
    why := "whether an event is clinically well known as expected, with some predictability, is a clinical judgement" }

/-- Rulebook čl. 10 st. 1 tač. e item 4. -/
def clinicallyAcceptable : OpenTerm Event :=
  { term := "klinički prihvatljivi u smislu koristi za pojedinačnog pacijenta"
    source := rulebookSrc "čl. 10 st. 1 tač. e"
    decidedBy := "the manufacturer with a clinical expert (čl. 10 st. 2), under the Agency's supervision"
    why := "whether an event is clinically acceptable against the benefit to the patient is a clinical judgement" }

/-- Law čl. 72 st. 1 with čl. 121 st. 1 (quoted in the module header).

Conditions encoded: an adverse effect of a medical device that the person (here the manufacturer) discovered or
suspected in its work. No exception. Compliant: the Agency is informed. -/
def mustReport : Norm Event Conduct :=
  { source := lawSrc "čl. 72 st. 1 (with čl. 121 st. 1)"
    scope := fun e => e.discoveredInWork = true ∧ e.adverseEvent = true
    deontic := .duty fun _ c => c.reported = true }

/-- Rulebook čl. 10 st. 1 tač. e, with st. 2 (quoted in the module header).

Conditions encoded: an adverse event of the device (čl. 4 tač. 2); items 1 and 3 (facts); items 2 and 4 (open terms);
a clinical expert in the decision (st. 2). Allowed: not reporting. -/
def needNotReport : Norm Event Conduct :=
  { source := rulebookSrc "čl. 10 st. 1 tač. e (with st. 2)"
    scope := fun e => e.adverseEvent = true ∧ e.inLabelling = true ∧ clinicallyKnown.Holds e ∧
      e.inTechnicalFile = true ∧ clinicallyAcceptable.Holds e ∧ e.clinicalExpert = true
    deontic := .permission fun _ c => c.reported = false }

/-- Witness: the manufacturer of an orthopaedic implant learns from a hospital, in its vigilance work, that the
implant, used as intended, caused in a patient a known side effect that could seriously worsen the patient's health;
the effect is clearly stated in the labelling and documented in the technical file with a risk assessment, and the
manufacturer decided with a clinical expert. -/
def witness : Event :=
  { discoveredInWork := true, adverseEvent := true, inLabelling := true, inTechnicalFile := true,
    clinicalExpert := true }

theorem law_applies : mustReport.applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem rulebook_applies (hdet : Determined [clinicallyKnown, clinicallyAcceptable] witness) :
    needNotReport.applies witness :=
  Norm.applies_of_no_exceptions rfl
    ⟨rfl, rfl, hdet _ (by simp), rfl, hdet _ (by simp), rfl⟩

theorem collide (hdet : Determined [clinicallyKnown, clinicallyAcceptable] witness) :
    Collide needNotReport mustReport witness :=
  ⟨rulebook_applies hdet, law_applies, ⟨⟨false⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: a manufacturer learns of a known side effect of its implant, stated in the labelling and
the technical file, which could seriously worsen a patient's health. If the event is clinically well known as expected
and clinically acceptable for the patient (items 2 and 4, open terms taken as a hypothesis), the rulebook says it need
not be reported (čl. 10 st. 1 tač. e); the law requires every legal person that discovers or suspects an adverse effect
of a device in its work to inform the Agency (čl. 72 st. 1 with čl. 121 st. 1), without exception. The rulebook allows
what its law forbids. A state bylaw against the state law, neither yields: no reconciling rule decides (*lex superior*
names the law). -/
theorem conflict (hdet : Determined [clinicallyKnown, clinicallyAcceptable] witness) :
    GenuineConflict needNotReport mustReport :=
  ⟨witness, collide hdet, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: an event not stated in the labelling: tač. e does not release it, nothing collides. -/
theorem no_collision_not_labelled (e : Event) (h : e.inLabelling = false) :
    ¬ Collide needNotReport mustReport e := by
  intro ⟨⟨⟨_, hl, _⟩, _⟩, _, _⟩
  rw [h] at hl
  exact Bool.noConfusion hl

/-- Control: without a clinical expert in the decision (st. 2), the release does not govern. -/
theorem no_collision_without_expert (e : Event) (h : e.clinicalExpert = false) :
    ¬ Collide needNotReport mustReport e := by
  intro ⟨⟨⟨_, _, _, _, _, hx⟩, _⟩, _, _⟩
  rw [h] at hx
  exact Bool.noConfusion hx

end BihLaw.Findings.Bih0590
