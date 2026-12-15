import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0080, cross-check (MH-316)

Second formalization, written without reading `BihLaw.Findings.Bih0080` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/brcko/zakon-o-koncesijama-u-brcko-distriktu-bosne-i-hercegovine/` (39/25, the law as
adopted; it has no amending act) and `corpus/state/zakon-o-javnim-nabavkama/` (39/14, 59/22, 50/24).

**The provisions.** Zakon o koncesijama u Brčko distriktu Bosne i Hercegovine (Službeni glasnik
Brčko distrikta BiH 39/25):

* čl. 29 st. 1: "Ugovor o koncesiji ne smije se zaključiti prije isteka roka za žalbu, koji iznosi
  15 dana od dana dostave odluke o davanju koncesije svakom ponuđaču."
* čl. 46 st. 1: "Apelaciona komisija nadležna je za rješavanje o žalbama u vezi s postupcima
  davanja koncesije."
* čl. 46 st. 2: "Pravna zaštita u postupku davanja koncesije uređena ovim zakonom provodi se u
  skladu s pravilima propisa kojima se uređuju javne nabavke, u smislu vrijednosnih razreda i
  primijenjenog postupka."
* čl. 46 st. 3: "Pravna zaštita u postupku davanja koncesija iz člana 18 stava 2 ovog zakona provodi
  se u skladu s pravilima propisa kojima se uređuju javne nabavke, a koji se odnose na otvoreni
  postupak."
* čl. 18 st. 2: "Na postupak davanja koncesije za javne usluge procijenjene vrijednosti jednake ili
  veće od 250.000,00 KM, te koncesije za javne radove, na odgovarajući način se primjenjuju odredbe
  propisa kojima se uređuju javne nabavke o otvorenom, ograničenom, pregovaračkom postupku javne
  nabavke, s objavom obavještenja." St. 3: "Postupak davanja koncesije iz stava 2 ne primjenjuje se
  na koncesije koje inicira sektorski organ za obavljanje djelatnosti iz područja plina, …"
* čl. 6 (the law does not apply to concessions under procedures of an international organisation,
  under an international agreement, or where a public enterprise of the District performs the works
  or services) and čl. 64 st. 1 (procedures begun before the law entered into force are finished
  under the old law): exceptions to both norms.

Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24), čl. 101 (the "propis kojim se
uređuju javne nabavke"; it binds every level, Brčko included, and has no Brčko counterpart):

* st. 1: "Žalba se izjavljuje: … d) u roku od deset dana od prijema odluke o kvalificiranosti
  kandidata ili odluke o izboru najpovoljnijeg ponuđača ili odluke o poništenju postupka;"
* st. 5: "U postupku nabavke koji se provodi putem konkurentskog zahtjeva žalba se izjavljuje u roku
  od pet dana od: … c) prijema odluke o izboru najpovoljnijeg ponuđača …"
* st. 6: "U postupku direktnog sporazuma žalba nije dopuštena."
* čl. 100 st. 2: a late ("neblagovremena") or inadmissible ("nedopuštena") appeal is rejected
  ("odbacit će je zaključkom").

**The collision.** The Government awards a concession for the economic use of a general good
(čl. 3 st. 2 tač. a), so not one of čl. 18 st. 2, after a public notice and tenders. The award
decision is served on a tenderer, who lodges an appeal on the twelfth day, otherwise in order.
Under čl. 29 st. 1 the appeal deadline is 15 days from service, so the appeal is timely and must be
examined. Under čl. 46 st. 2 the procurement rules govern legal protection; under any procedure they
can point to, the deadline against the decision selecting the best tenderer is ten days (ZJN čl. 101
st. 1 tač. d), five days (st. 5 tač. c), or there is no appeal (st. 6): in every case the appeal is
rejected. No conduct of the body examining it honours both. Both provisions are of one act; their
conditions are the same (an appeal against a served award decision); neither says it prevails:
genuine (`conflict`, and `collide_any_procedure` for every procedure).

**Readings.**

* čl. 29 st. 1 names "rok za žalbu" and fixes it at 15 days; read as the appeal deadline, not only
  as a standstill period. (ZJN čl. 98 st. 1 has a 15-day standstill beside a ten-day appeal deadline,
  which suggests the drafters took the standstill; the text, however, calls it the appeal deadline.)
* "u smislu vrijednosnih razreda i primijenjenog postupka" (čl. 46 st. 2): which ZJN procedure a
  concession corresponds to is a reading (value classes of ZJN čl. 14, the procedure applied). It
  does not matter here: no procedure of ZJN čl. 101 gives 15 days against the selection decision
  (`collide_any_procedure`), so no `OpenTerm` is needed.
* The award decision ("odluka o davanju koncesije", čl. 2 tač. h, čl. 25 st. 4) is the act served on
  the tenderers that selects the concessionaire; it is the counterpart of the ZJN "odluka o izboru
  najpovoljnijeg ponuđača". "dostava" (Brčko) and "prijem" (ZJN) of the decision are the same day
  for the appellant.
* The situation type covers only appeals by a tenderer against a served award decision in a
  competitive procedure (notice and tenders), for both norms alike. Concessions on request (čl. 28),
  appeals against other decisions (qualification, cancellation) and the other admissibility
  conditions (legitimacy, fee, form) are left unmodelled; the appeal is taken to meet the latter.
* čl. 46 st. 3 is read as an exception to st. 2 for the concessions of čl. 18 st. 2 (the special
  rule within the article). For those concessions it points to the open procedure (ten days, ZJN
  čl. 101 st. 1 tač. d), and it is strictly narrower than čl. 29 st. 1, so by *lex specialis* it is
  `Settled` over čl. 29 st. 1 (`settled_within_art18`). Outside čl. 18 st. 2 nothing narrower
  decides between čl. 29 st. 1 and čl. 46 st. 2.
* čl. 3 st. 9 ("Na pitanja koja nisu uređena ovim zakonom … se primjenjuju propisi kojima se uređuju
  javne nabavke") does not make čl. 46 st. 2 subsidiary: čl. 46 st. 2 is a referral of its own, with
  no "ako ovim zakonom nije drugačije određeno"; so no `yields` is set.
-/

namespace BihLaw.Findings.Bih0080CrossCheck

open BihLaw

/-- The kind of concession (čl. 3 st. 2). -/
inductive Kind where
  /-- "koncesija za privredno korištenje općeg ili drugog dobra" (tač. a) -/
  | economicUse
  /-- "koncesija za javne radove" (tač. b) -/
  | publicWorks
  /-- "koncesija za javne usluge" (tač. c) -/
  | publicServices
  deriving Repr, DecidableEq

/-- The procurement procedure whose rules ZJN čl. 101 attaches the deadline to, as čl. 46 st. 2
maps the concession onto one ("u smislu vrijednosnih razreda i primijenjenog postupka"). -/
inductive Procedure where
  /-- a procedure under ZJN čl. 101 st. 1 (open, restricted, negotiated, competition, dialogue) -/
  | general
  /-- "konkurentski zahtjev" (ZJN čl. 101 st. 5) -/
  | competitiveRequest
  /-- "direktni sporazum" (ZJN čl. 101 st. 6) -/
  | directAgreement
  deriving Repr, DecidableEq

/-- An appeal by a tenderer against the award decision in a competitive concession procedure of
Brčko District. Days count from the service of the decision on the appellant. -/
structure Situation where
  kind : Kind
  /-- the concession's estimated value, KM -/
  value : Nat
  /-- čl. 18 st. 3: initiated by a sector body for one of the listed activities -/
  sectorInitiated : Bool
  /-- čl. 6: awarded under an international organisation's procedure or an international agreement,
  or the works or services are performed by a public enterprise of the District -/
  exempt : Bool
  /-- čl. 64 st. 1: the procedure began before the law entered into force -/
  begunUnderOldLaw : Bool
  /-- the award decision was served on the appellant ("dostava", čl. 25 st. 4; "prijem", ZJN) -/
  awardServed : Bool
  /-- the ZJN procedure the concession corresponds to (čl. 46 st. 2) -/
  procedure : Procedure
  /-- the day after service on which the appeal is lodged -/
  appealDay : Nat
  deriving Repr, DecidableEq

/-- What the body examining the appeal does with it. -/
structure Conduct where
  /-- rejects it without examining the merits, as late or inadmissible (ZJN čl. 100 st. 2) -/
  rejects : Bool
  deriving Repr, DecidableEq

/-- The concessions of čl. 18 st. 2: public services of estimated value of at least 250.000,00 KM,
and public works, unless initiated by a sector body (st. 3). -/
def Art18st2 (s : Situation) : Prop :=
  (s.kind = .publicWorks ∨ (s.kind = .publicServices ∧ 250000 ≤ s.value)) ∧
    s.sectorInitiated = false

/-- ZJN čl. 101: whether an appeal against the selection decision lodged on `day` is in time. -/
def zjnTimely : Procedure → Nat → Bool
  | .general, d => decide (d ≤ 10)
  | .competitiveRequest, d => decide (d ≤ 5)
  | .directAgreement, _ => false

def act : String := "Zakon o koncesijama u Brčko distriktu Bosne i Hercegovine"

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act,
    gazette := "Službeni glasnik Brčko distrikta BiH 39/25", article }

/-- čl. 6: the law does not apply. -/
def exemptArt6 : Exception Situation :=
  { source := src "čl. 6 st. 1, 2", holds := fun s => s.exempt = true }

/-- čl. 64 st. 1: a procedure begun before the law is finished under the old law. -/
def transitional : Exception Situation :=
  { source := src "čl. 64 st. 1", holds := fun s => s.begunUnderOldLaw = true }

/-- čl. 46 st. 3 taken out of st. 2: the concessions of čl. 18 st. 2. -/
def art46st3 : Exception Situation :=
  { source := src "čl. 46 st. 3", holds := Art18st2 }

/-- čl. 29 st. 1: "rok za žalbu, koji iznosi 15 dana od dana dostave odluke o davanju koncesije
svakom ponuđaču". Condition: the award decision served on the tenderer. Duty: an appeal lodged within
15 days is in time and is not rejected as late; a later one is. -/
def fifteenDays : Norm Situation Conduct :=
  { source := src "čl. 29 st. 1",
    scope := fun s => s.awardServed = true,
    exceptions := [exemptArt6, transitional],
    deontic := .duty fun s c => c.rejects = decide (15 < s.appealDay) }

/-- čl. 46 st. 2 with ZJN čl. 101 st. 1 tač. d, st. 5 tač. c, st. 6. Condition: legal protection in
a concession procedure governed by the law, here an appeal against the award decision served on the
tenderer. Duty: the deadline of the procurement procedure the concession corresponds to applies; an
appeal outside it (or any appeal in a direct agreement) is rejected (ZJN čl. 100 st. 2). Exception:
st. 3, for the concessions of čl. 18 st. 2. -/
def procurementRules : Norm Situation Conduct :=
  { source := src "čl. 46 st. 2 (ZJN čl. 101 st. 1 tač. d, st. 5 tač. c, st. 6)",
    scope := fun s => s.awardServed = true,
    exceptions := [exemptArt6, transitional, art46st3],
    deontic := .duty fun s c => c.rejects = !(zjnTimely s.procedure s.appealDay) }

/-- čl. 46 st. 3 with ZJN čl. 101 st. 1 tač. d. Condition: an appeal against the award decision in a
concession of čl. 18 st. 2. Duty: the open-procedure deadline, ten days. -/
def openProcedureRules : Norm Situation Conduct :=
  { source := src "čl. 46 st. 3 (ZJN čl. 101 st. 1 tač. d)",
    scope := fun s => s.awardServed = true ∧ Art18st2 s,
    exceptions := [exemptArt6, transitional],
    deontic := .duty fun s c => c.rejects = decide (10 < s.appealDay) }

/-- The witness: a concession for the economic use of a general good (not čl. 18 st. 2), worth
100.000 KM, mapped to an open procedure; the award decision served; the appeal lodged on day 12. -/
def witness : Situation :=
  { kind := .economicUse, value := 100000, sectorInitiated := false, exempt := false,
    begunUnderOldLaw := false, awardServed := true, procedure := .general, appealDay := 12 }

/-- In the witness, under whichever procedure čl. 46 st. 2 points to, the two norms collide. -/
theorem collide_any_procedure (p : Procedure) :
    Collide fifteenDays procurementRules { witness with procedure := p } := by
  refine ⟨⟨rfl, ?_⟩, ⟨rfl, ?_⟩, ?_⟩
  · intro e he
    simp [fifteenDays, exemptArt6, transitional, witness] at he
    rcases he with rfl | rfl <;> simp [exemptArt6, transitional, witness]
  · intro e he
    simp [procurementRules, exemptArt6, transitional, art46st3, witness] at he
    rcases he with rfl | rfl | rfl <;> simp [exemptArt6, transitional, art46st3, Art18st2, witness]
  · intro c ⟨h1, h2⟩
    cases p <;> simp [witness, zjnTimely] at h1 h2 <;> rw [h1] at h2 <;> cases h2

theorem collide : Collide fifteenDays procurementRules witness :=
  collide_any_procedure .general

theorem unsettled : ¬ Settled fifteenDays procurementRules ∧ ¬ Settled procurementRules fifteenDays :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A tenderer served with the award decision of a concession for the economic use of a general
good lodges an appeal on the twelfth day: čl. 29 st. 1 makes it timely (15 days), čl. 46 st. 2 with
ZJN čl. 101 st. 1 tač. d makes it late (ten days). -/
theorem conflict : GenuineConflict fifteenDays procurementRules :=
  ⟨witness, collide, unsettled⟩

/-- Within the ten days both norms are honoured by examining the appeal: the collision is the window
of days 11 to 15 (for the general procedures). -/
theorem no_clash_within_ten (s : Situation) (hp : s.procedure = .general) (hd : s.appealDay ≤ 10) :
    ¬ Deontic.Clash fifteenDays.deontic procurementRules.deontic s := by
  intro h
  apply h ⟨false⟩
  simp [fifteenDays, procurementRules, zjnTimely, hp]
  omega

/-- For the concessions of čl. 18 st. 2, čl. 46 st. 2 is defeated by st. 3, and st. 3 is strictly
narrower than čl. 29 st. 1 with no clause on priority: *lex specialis* settles it for st. 3. -/
theorem settled_within_art18 : Settled openProcedureRules fifteenDays := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.1, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  exact ⟨witness, rfl, fun h => by simp [openProcedureRules, Art18st2, witness] at h⟩

end BihLaw.Findings.Bih0080CrossCheck
