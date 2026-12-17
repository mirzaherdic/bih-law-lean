import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0184, cross-check (MH-450)

Second formalization, written without reading `BihLaw.Findings.Bih0184`, the finding's explanation or
its `FINDINGS.md` entry (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-obaveznom-zdravstvenom-osiguranju/` (čl. 1–4, 56–60),
`corpus/rs/pravilnik-o-postupku-odobravanja-lijecenja-izvan-republike-srpske-i-nacinu-ostvarivanja-zdravstvene-zastite-u-inostranstvu/`
(čl. 1–3, 16–27) and
`corpus/state/sporazum-izmedju-bosne-i-hercegovine-i-savezne-republike-jugoslavije-o-socijalnom-osiguranju/`
(čl. 1–4, 10–14).

**The law.** Zakon o obaveznom zdravstvenom osiguranju (Službeni glasnik Republike Srpske 93/22,
132/22, 67/26; čl. 57–59 as in 93/22, no amendment touches them):

* čl. 3 st. 2: "Prava iz obaveznog zdravstvenog osiguranja ostvaruju se i koriste u sadržaju, obimu i
  na način uređen ovim zakonom."
* čl. 57 st. 1: "Korišćenje zdravstvene zaštite za vrijeme boravka u inostranstvu iz sredstava
  obaveznog zdravstvenog osiguranja podrazumijeva zdravstvenu zaštitu koja se pruža osiguranom licu za
  vrijeme boravka u državama sa kojima je BiH zaključila ili preuzela međunarodne ugovore."
  St. 2: "… osigurano lice može koristiti zdravstvenu zaštitu … u javnim zdravstvenim ustanovama."
* čl. 58 st. 1: "Pravo na zdravstvenu zaštitu za vrijeme boravka u inostranstvu ima osiguranik koji je:
  … 3) na službenom putu, 4) na redovnom školovanju u inostranstvu, 5) na privremenom boravku u
  inostranstvu."
* čl. 59 st. 1: "Osiguranik iz člana 58. stav 1. t. 1) do 4) ovog zakona ima pravo na korišćenje
  zdravstvene zaštite u inostranstvu koja se ne može odgoditi do njegovog povratka u Republiku, ako
  međunarodnim ugovorom nije drugačije određeno."

**The bylaw.** Pravilnik o postupku odobravanja liječenja izvan Republike Srpske i načinu
ostvarivanja zdravstvene zaštite u inostranstvu (Službeni glasnik Republike Srpske 106/23; issued under
ZZO čl. 57 st. 4):

* čl. 21 st. 1: "Осигурана лица на службеном путу, на редовном школовању и на привременом боравку
  ради приватног посла у иностранству остварују здравствену заштиту у иностранству уколико им је прије
  њиховог одласка у иностранство утврђено да не болују од акутних или хроничних болести за које је
  потребно дуже или стално лијечење, односно да се не налазе у стању које би убрзо по доласку у
  иностранство захтијевало дуже лијечење, односно смјештај у стационарну здравствену установу, те им
  је на основу тога издат Инообразац."
* čl. 21 st. 7: "Уколико је на обрасцу из става 2. овог члана здравствено стање осигураног лица
  оцијењено као нестабилно (не препоручује се путовање), на основу захтјева осигураног лица Фонд не
  издаје Инообразац."

**The treaty.** Sporazum između BiH i SRJ o socijalnom osiguranju (Službeni glasnik BiH – Međunarodni
ugovori 16/03), čl. 11 st. 1 tač. 3: the person has the right to health care from the carrier of the
place of stay "pod uslovom da: … 3. njegovo stanje za vrijeme boravka u drugoj državi ugovornici
zahtjeva hitno pružanje zdravstvene zaštite, a lice nije otišlo u tu državu ugovornicu u cilju
liječenja."

**The collision.** An insured worker of RS travels to Serbia on an official trip. Before departure the
chosen doctor found a chronic disease that needs permanent treatment and rated the health "unstable",
so the Fund refused the Ino-form (čl. 21 st. 7). In Serbia the worker needs care that cannot wait
until return, at a public health institution; the condition requires urgent care and the worker did
not travel for treatment. The law (čl. 59 st. 1 with čl. 58 st. 1 tač. 3): the worker has the right
to that care at the expense of compulsory insurance; the treaty with Serbia does not provide otherwise
for this case (čl. 11 st. 1 tač. 3 grants it, with no health condition either). The Pravilnik (čl. 21
st. 1, read a contrario): persons on an official trip obtain care abroad only if found free of such
diseases and given the Ino-form; this worker does not. A bylaw against its law, neither yielding:
genuine (`conflict`); *lex superior* names the law (`law_prevails`).

**Readings.**

* Čl. 59 st. 1 "ima pravo" is a permission: the insured may obtain the care at the expense of
  compulsory insurance. Čl. 21 st. 1 "остварују … уколико" is read as a condition ("only if"), so a
  contrario those not found free of such diseases, or without the Ino-form, do not obtain care abroad
  at the expense of compulsory insurance: a duty (`notCovered`). Read only as a sufficient condition
  (those certified surely obtain care), it would not collide; st. 7 (the Fund refuses the form when the
  health is unstable) and st. 5 (the form is issued on the proofs of st. 1) are the reason for the
  first reading.
* The situation type covers stays in Serbia only, the treaty state whose agreement is in `corpus/`
  (the BiH–SRJ agreement, ZZO čl. 57 st. 1). That restriction applies to both norms alike.
* "ako međunarodnim ugovorom nije drugačije određeno" is an `Exception` of čl. 59 st. 1, sourced to that
  article. It is read as: the treaty withholds or conditions the care in the case. For Serbia,
  čl. 11 st. 1 tač. 3 grants care where the condition "zahtjeva hitno pružanje zdravstvene zaštite" and
  the person did not go there for treatment; so the exception holds where either fails. Whether a
  condition requires urgent care is a medical judgment (`urgent`, an `OpenTerm`).
* "koja se ne može odgoditi do njegovog povratka u Republiku" is a medical judgment too (`cannotWait`).
  The conflict theorem takes both terms as determined in the witness.
* Čl. 57 st. 2 (public health institutions) is a condition on the care of čl. 59 st. 1; the
  Pravilnik's čl. 16 st. 2 says the same, and the witness meets it.
* The law's "osiguranik" (the insured worker himself or herself) is the narrower person of the two;
  the Pravilnik's "осигурана лица" includes it.
-/

namespace BihLaw.Findings.Bih0184CrossCheck

open BihLaw

/-- Why the insured person stays abroad (ZZO čl. 58 st. 1). -/
inductive Purpose where
  /-- t. 1: posted to work or training by an employer seated in the Republic -/
  | postedWork
  /-- t. 2: at work in a diplomatic or consular mission of BiH -/
  | diplomaticMission
  /-- t. 3: official trip -/
  | officialTrip
  /-- t. 4: regular schooling abroad -/
  | regularSchooling
  /-- t. 5: temporary stay abroad -/
  | temporaryStay
  deriving Repr, DecidableEq

/-- An insured person of RS staying in Serbia who needs health care there. -/
structure Stay where
  /-- the person is an "osiguranik" (ZZO čl. 58 st. 1) -/
  osiguranik : Bool
  purpose : Purpose
  /-- a temporary stay is for private business (Pravilnik čl. 21 st. 1 "ради приватног посла") -/
  privateBusiness : Bool
  /-- before departure it was found that the person does not suffer from acute or chronic diseases
  needing longer or permanent treatment, nor is in a state that would soon need longer treatment or
  in-patient care (Pravilnik čl. 21 st. 1) -/
  foundFreeBeforeDeparture : Bool
  /-- the Ino-form was issued (Pravilnik čl. 21 st. 1, 6, 7) -/
  inoFormIssued : Bool
  /-- the care is sought in a public health institution of Serbia (ZZO čl. 57 st. 2) -/
  publicInstitution : Bool
  /-- the person went to Serbia in order to be treated (Sporazum čl. 11 st. 1 tač. 3) -/
  wentForTreatment : Bool
  deriving Repr, DecidableEq

/-- Whether the care abroad is obtained at the expense of compulsory health insurance. -/
inductive Care where
  | covered
  | notCovered
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def pravilnikSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку одобравања лијечења изван Републике Српске и начину остваривања здравствене заштите у иностранству",
    gazette := "Službeni glasnik Republike Srpske 106/23", article }

/-- ZZO čl. 59 st. 1. -/
def cannotWait : OpenTerm Stay :=
  { term := "zdravstvene zaštite u inostranstvu koja se ne može odgoditi do njegovog povratka u Republiku",
    source := lawSrc "čl. 59 st. 1",
    decidedBy := "the treating doctor abroad and the Fund (its organisational unit informed under čl. 60 st. 1), under review in the Fund's procedure (čl. 3 st. 8, 9)",
    why := "the law gives no criteria for care that cannot be postponed until return" }

/-- Sporazum BiH–SRJ čl. 11 st. 1 tač. 3. -/
def urgent : OpenTerm Stay :=
  { term := "njegovo stanje za vrijeme boravka u drugoj državi ugovornici zahtjeva hitno pružanje zdravstvene zaštite",
    source := { jurisdiction := .state, rank := .law,
                act := "Sporazum između Bosne i Hercegovine i Savezne Republike Jugoslavije o socijalnom osiguranju",
                gazette := "Službeni glasnik BiH – Međunarodni ugovori 16/03", article := "čl. 11 st. 1 tač. 3" },
    decidedBy := "the treating doctor of the carrier of the place of stay in Serbia and the competent carrier",
    why := "the agreement gives no criteria for a condition requiring urgent care" }

/-- ZZO čl. 59 st. 1 "ako međunarodnim ugovorom nije drugačije određeno": the BiH–SRJ agreement
withholds the care where its čl. 11 st. 1 tač. 3 is not met. -/
def treatyOtherwise : Exception Stay :=
  { source := lawSrc "čl. 59 st. 1",
    holds := fun s => ¬ (urgent.Holds s ∧ s.wentForTreatment = false) }

/-- ZZO čl. 59 st. 1 with čl. 58 st. 1 t. 1–4 and čl. 57 st. 1–2. Conditions: an "osiguranik" posted
to work, at a mission, "na službenom putu" or "na redovnom školovanju"; staying in a treaty state
(Serbia, by the situation type); care "koja se ne može odgoditi do njegovog povratka"; in a public
health institution. Permission: "ima pravo na korišćenje zdravstvene zaštite u inostranstvu".
Exception: "ako međunarodnim ugovorom nije drugačije određeno". -/
def lawRight : Norm Stay Care :=
  { source := lawSrc "čl. 59 st. 1",
    enacted := 20220929,
    scope := fun s => s.osiguranik = true ∧
      (s.purpose = .postedWork ∨ s.purpose = .diplomaticMission ∨ s.purpose = .officialTrip ∨
        s.purpose = .regularSchooling) ∧
      cannotWait.Holds s ∧ s.publicInstitution = true,
    exceptions := [treatyOtherwise],
    deontic := .permission fun _ c => c = .covered }

/-- Pravilnik čl. 21 st. 1 (a contrario), with st. 7. Conditions: persons "на службеном путу, на
редовном школовању и на привременом боравку ради приватног посла у иностранству" to whom it was not
found before departure that they are free of such diseases, or who were not issued the Ino-form.
Duty: they do not obtain care abroad at the expense of compulsory insurance. -/
def pravilnikCondition : Norm Stay Care :=
  { source := pravilnikSrc "čl. 21 st. 1 (a contrario)",
    enacted := 20231216,
    scope := fun s =>
      (s.purpose = .officialTrip ∨ s.purpose = .regularSchooling ∨
        (s.purpose = .temporaryStay ∧ s.privateBusiness = true)) ∧
      (s.foundFreeBeforeDeparture = false ∨ s.inoFormIssued = false),
    deontic := .duty fun _ c => c = .notCovered }

/-- The witness: an insured worker on an official trip to Serbia, found before departure to suffer
from a chronic disease needing permanent treatment, refused the Ino-form, who did not go for
treatment and needs care at a public health institution. -/
def witness : Stay :=
  { osiguranik := true, purpose := .officialTrip, privateBusiness := false,
    foundFreeBeforeDeparture := false, inoFormIssued := false, publicInstitution := true,
    wentForTreatment := false }

theorem collide (h : Determined [cannotWait, urgent] witness) :
    Collide lawRight pravilnikCondition witness := by
  have hc : cannotWait.Holds witness := h cannotWait (by simp)
  have hu : urgent.Holds witness := h urgent (by simp)
  refine ⟨⟨⟨rfl, Or.inr (Or.inr (Or.inl rfl)), hc, rfl⟩, ?_⟩,
    ⟨⟨Or.inl rfl, Or.inl rfl⟩, fun e he => by cases he⟩, .covered, rfl, ?_⟩
  · intro e he
    simp only [lawRight, List.mem_singleton] at he
    subst he
    exact fun hn => hn ⟨hu, rfl⟩
  · show ¬ (Care.covered = Care.notCovered)
    decide

/-- A bylaw against its law, neither yielding: not settled either way. -/
theorem unsettled :
    ¬ Settled lawRight pravilnikCondition ∧ ¬ Settled pravilnikCondition lawRight :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- *Lex superior*: in the witness the law is the norm to apply (it does not settle the conflict:
the Pravilnik is unlawful where it collides). -/
theorem law_prevails (h : Determined [cannotWait, urgent] witness) :
    Prevails lawRight pravilnikCondition witness :=
  have hcol := collide h
  (superior_beats_posterior (a := lawRight) (b := pravilnikCondition) rfl (by decide) (fun h => h) (fun h => h) hcol.1 hcol.2.1).2

/-- An insured worker on an official trip to Serbia, found before departure to suffer from a chronic
disease needing permanent treatment and so refused the Ino-form, needs care in Serbia that cannot wait
until return, at a public health institution; the condition requires urgent care and the worker did
not go to Serbia for treatment. ZZO čl. 59 st. 1 gives the right to that care (the BiH–SRJ agreement
not providing otherwise); Pravilnik čl. 21 st. 1 withholds it. -/
theorem conflict (h : Determined [cannotWait, urgent] witness) :
    GenuineConflict lawRight pravilnikCondition :=
  ⟨witness, collide h, unsettled⟩

end BihLaw.Findings.Bih0184CrossCheck
