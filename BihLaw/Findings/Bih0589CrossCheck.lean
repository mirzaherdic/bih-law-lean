import BihLaw.Defeasible

/-!
# BIH-0589, cross-check (MH-681)

Second, blind formalization of BIH-0589: within the Pravilnik o proizvodnji i prometu na veliko
medicinskih sredstava (Službeni glasnik BiH 71/12, ispravka 64/13), the import of a registered medical
device made abroad is allowed without special consent (čl. 13 st. 1, with st. 6) and forbidden by čl. 12
tač. b, because the legal person that made it is not entered in the Registar proizvođača medicinskih
sredstava, which čl. 4 st. 6 opens only to manufacturers seated in BiH. Written from the claim and the
articles in `corpus/` only, before opening the first module or the finding's explanation.

## The text (71/12, ispravka 64/13; not consolidated, the Ispravka touches čl. 3 and čl. 7 only)

* čl. 1 st. 2: "Proizvođač medicinskog sredstva je pravna osoba koja je ovlaštena i odgovorna za
  proizvodnju, razvoj, kontrolu kvaliteta, pakovanje i označavanje medicinskih sredstava bez obzira da li
  je medicinsko sredstvo samo proizvelo ili ga je u njegovo ime proizvela treća osoba."
* čl. 4 st. 6: "Rješenje o upisu u Registar proizvođača medicinskih sredstava izdaje se na period od 5
  godina i izdaje se samo za proizvođače sa sjedištem (mjestom proizvodnje) na teritoriji BiH."
* čl. 6 st. 1: "Promet medicinskih sredstva na veliko obuhvata nabavu, skladištenje, prevoz i prodaju
  medicinskih sredstava, uključujući uvoz i izvoz."
* čl. 12: "Medicinska sredstva se ne mogu prometovati, niti plasirati na tržište: … b) ako su
  proizvedena od strane pravne osobe koja nije upisana u Registar proizvođača medicinskih sredstava; …"
* čl. 13 st. 1: "Medicinska sredstva za koja je izdato rješenje o upisu u Registar medicinskih sredstava,
  uvoze se bez posebne saglasnosti Agencije."
* čl. 13 st. 6: "Ako uvoz ne obavlja nositelj rješenja o upisu u Registar medicinskih sredstava, uvoznik
  se obavezuje da od nositelja rješenja o upisu u Registar medicinskih sredstava ili proizvođača
  medicinskih sredstava pribavi pisanu izjavu o saglasnosti za uvoz registriranog medicinskog sredstva i
  priloži nadležnoj carinskoj ispostavi."

A device made abroad can be entered in the Registar medicinskih sredstava: the Pravilnik o medicinskim
sredstvima (Službeni glasnik BiH 4/10), čl. 65 st. 5, "Zahtjev za upis u Registar medicinskih sredstava
podnosi proizvođač medicinskih sredstava sa sjedištem u BiH ili pravna osoba koja zastupa stranog
proizvođača i ima sjedište u BiH". Its manufacturer, seated and producing abroad, can never be entered in
the Registar proizvođača (čl. 4 st. 6), so tač. b of čl. 12 reaches every such device, and the import is
trade (čl. 6 st. 1; čl. 12 sits in the part on trade, "DIO DRUGI - PROMET MEDICINSKIH SREDSTAVA").

**Conditions, as encoded.**

* čl. 13 st. 1 with st. 6 (the permission): a medical device entered in the Registar medicinskih
  sredstava; the conduct is its import; the importer is the holder of the registration, or holds the
  holder's or the manufacturer's written statement of consent (st. 6, written as a condition, the narrower
  reading: it is phrased as the importer's obligation); on or after the rulebook's entry into force
  (čl. 18: 19. 9. 2012). Allowed: the import, without the Agency's consent.
* čl. 12 tač. b (the prohibition): a medical device; made by a legal person not entered in the Registar
  proizvođača; any trade in it or placing it on the market (import included, čl. 6 st. 1); on or after
  19. 9. 2012. Compliant: the trade act is not done. The other grounds of čl. 12 (unregistered device,
  no quality documents, wrong labelling, expired) are separate grounds, each enough on its own; the
  witness meets none of them, so they are not modelled.
* čl. 4 st. 6 is an invariant of the situation type (`regImpliesSeat`): a manufacturer entered in the
  Registar proizvođača has its seat (place of production) in BiH.

**Readings and doubts.**

* *čl. 13 st. 1 is a permission to import registered devices.* "uvoze se bez posebne saglasnosti" says
  registered devices are imported, and imported without the Agency's consent; read with st. 2 ("mogu se
  uvoziti samo uz saglasnost") it is the permissive half of a pair. It could instead be read as lifting
  only the consent requirement, leaving the import subject to every condition of čl. 12 (no one would
  read st. 1 as letting an expired registered device in, tač. e). On that reading st. 1 and tač. b can
  both be honoured (a registered device of a foreign manufacturer is simply never imported), but st. 1,
  st. 6 (the "proizvođač" consenting to the import) and čl. 15 tač. d (the "EC-certifikat", or the "Free
  Sale Certificate" of the state "iz koje se izvozi") then lose their ordinary field, foreign-made devices:
  importing is, in the ordinary case, bringing in what was made abroad. Expiry is a defect of a single
  item the import rule does not address; foreign manufacture is the premise of the import rule. This
  module takes the permission reading, which the claim states.
* *tač. b means what it says.* It could be narrowed by purpose to devices made in BiH (the only ones
  whose manufacturer can be registered), which would remove the conflict; no word of the rulebook does
  so. The law's čl. 106 st. 4 ("U slučaju da se medicinsko sredstvo proizvodi u inozemstvu, dužnost
  proizvođača preuzima dobavljač/uvoznik medicinskog sredstva u BiH") moves the manufacturer's duties of
  čl. 106 (the documents to submit to the Agency) to the importer; it does not make the importer the legal
  person "od strane" which the device "je proizvedeno", and čl. 4 st. 6 does not register importers.
* *čl. 1 st. 2*: a BiH legal person that has a device made abroad in its name is the manufacturer, and
  might be registered (seat in BiH, if its "mjesto proizvodnje" is read as the seat). The witness avoids
  this: its manufacturer is a foreign legal person, seated and producing abroad.

## Priority

Both provisions are of one act, rank and legal order, and neither says it yields or overrides. Their
conditions cross: st. 1 governs the import of a registered device of a registered BiH manufacturer, which
tač. b does not; tač. b governs a sale of a device of an unregistered manufacturer, which st. 1 does not.
So neither is the special rule, posterior does not order provisions of one act, and the conflict is
genuine (`unsettled_within_act_of_incomparable`).
-/

namespace BihLaw.Findings.Bih0589CrossCheck

open BihLaw

/-- The trade act (čl. 6 st. 1: "nabavu, skladištenje, prevoz i prodaju …, uključujući uvoz i izvoz"). -/
inductive Activity where
  | acquisition
  | storage
  | transport
  | sale
  | importing
  | exporting
  deriving DecidableEq, Repr

/-- A trade act in a medical device. -/
structure Situation where
  /-- the date, `YYYYMMDD` -/
  date : Nat
  /-- the product is a medical device -/
  medicalDevice : Bool
  /-- entered in the Registar medicinskih sredstava (čl. 13 st. 1) -/
  registered : Bool
  /-- the legal person that made the device is entered in the Registar proizvođača (čl. 12 tač. b) -/
  manufacturerRegistered : Bool
  /-- that legal person has its seat (place of production) in BiH (čl. 4 st. 6) -/
  manufacturerSeatInBiH : Bool
  /-- čl. 4 st. 6: only manufacturers seated in BiH are entered in the Registar proizvođača -/
  regImpliesSeat : manufacturerRegistered = true → manufacturerSeatInBiH = true
  /-- the trade act -/
  activity : Activity
  /-- the importer is the holder of the registration of the device (čl. 13 st. 6) -/
  importerIsHolder : Bool
  /-- the importer holds the written consent of the holder or the manufacturer (čl. 13 st. 6) -/
  holderConsentStatement : Bool

/-- What is done: the trade act is done or not. -/
structure Conduct where
  performs : Bool

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava",
    gazette := "Službeni glasnik BiH 71/12, ispravka 64/13", article }

/-- čl. 13 st. 1 with st. 6: "Medicinska sredstva za koja je izdato rješenje o upisu u Registar
medicinskih sredstava, uvoze se bez posebne saglasnosti Agencije." Conditions: a registered medical
device, imported, by the holder of the registration or with the holder's or manufacturer's written
consent (st. 6), on or after 19. 9. 2012 (čl. 18). Allowed: the import. -/
def importPermission : Norm Situation Conduct :=
  { source := pravilnik "čl. 13 st. 1 (with st. 6)"
    enacted := 20120919
    scope := fun s => 20120919 ≤ s.date ∧ s.medicalDevice = true ∧ s.registered = true ∧
      s.activity = .importing ∧ (s.importerIsHolder = true ∨ s.holderConsentStatement = true)
    deontic := .permission fun _ c => c.performs = true }

/-- čl. 12 tač. b: "Medicinska sredstva se ne mogu prometovati, niti plasirati na tržište: … b) ako su
proizvedena od strane pravne osobe koja nije upisana u Registar proizvođača medicinskih sredstava".
Conditions: a medical device made by a legal person not in the Registar proizvođača, any trade act
(import included, čl. 6 st. 1), on or after 19. 9. 2012. Compliant: the act is not done. -/
def tradeProhibition : Norm Situation Conduct :=
  { source := pravilnik "čl. 12 tač. b (with čl. 6 st. 1, čl. 4 st. 6)"
    enacted := 20120919
    scope := fun s => 20120919 ≤ s.date ∧ s.medicalDevice = true ∧ s.manufacturerRegistered = false
    deontic := .duty fun _ c => c.performs = false }

/-- The witness: on 1. 3. 2014 the BiH-seated representative of a foreign manufacturer, holder of the
registration of the manufacturer's device in the Registar medicinskih sredstava (Pravilnik 4/10 čl. 65
st. 5), imports that device. The manufacturer is seated and produces abroad, so it is not (and cannot be,
čl. 4 st. 6) in the Registar proizvođača. Čl. 13 st. 1 allows the import without the Agency's consent;
čl. 12 tač. b forbids trading the device, import included. -/
def witness : Situation :=
  { date := 20140301, medicalDevice := true, registered := true, manufacturerRegistered := false,
    manufacturerSeatInBiH := false, regImpliesSeat := fun h => h, activity := .importing,
    importerIsHolder := true, holderConsentStatement := false }

theorem collide : Collide importPermission tradeProhibition witness := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨⟨true⟩, rfl, ?_⟩⟩
  · exact ⟨by decide, rfl, rfl, rfl, Or.inl rfl⟩
  · intro e he; cases he
  · exact ⟨by decide, rfl, rfl⟩
  · intro e he; cases he
  · simp [tradeProhibition]

/-- st. 1 governs the import of a registered device of a registered BiH manufacturer; tač. b does not. -/
def domesticImport : Situation :=
  { date := 20140301, medicalDevice := true, registered := true, manufacturerRegistered := true,
    manufacturerSeatInBiH := true, regImpliesSeat := fun _ => rfl, activity := .importing,
    importerIsHolder := true, holderConsentStatement := false }

/-- tač. b governs the sale of a device of an unregistered manufacturer; st. 1 does not. -/
def foreignSale : Situation := { witness with activity := .sale }

theorem conflict : GenuineConflict importPermission tradeProhibition :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := domesticImport) ⟨by decide, rfl, rfl, rfl, Or.inl rfl⟩
        (by simp [tradeProhibition, domesticImport]))
      (not_moreSpecific_of (t := foreignSale) ⟨by decide, rfl, rfl⟩
        (by simp [importPermission, foreignSale]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- With čl. 4 st. 6: every import st. 1 allows of a device whose manufacturer is seated abroad is one
tač. b forbids. The collision is not a corner case; it is every foreign-made registered device. -/
theorem every_foreign_import_forbidden (s : Situation) (hp : importPermission.applies s)
    (hf : s.manufacturerSeatInBiH = false) : tradeProhibition.applies s := by
  obtain ⟨⟨hd, hm, _, _, _⟩, _⟩ := hp
  have hr : s.manufacturerRegistered = false := by
    cases h : s.manufacturerRegistered with
    | false => rfl
    | true => have := s.regImpliesSeat h; rw [hf] at this; cases this
  exact ⟨⟨hd, hm, hr⟩, by intro e he; cases he⟩

end BihLaw.Findings.Bih0589CrossCheck
