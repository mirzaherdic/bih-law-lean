import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0589: import of registered medical devices made abroad: allowed without special consent by the Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava (čl. 13 st. 1, with st. 6), forbidden by its čl. 12 tač. b for every device made by a legal person not entered in the Registar proizvođača medicinskih sredstava, which čl. 4 st. 6 opens only to manufacturers seated in BiH

Formalized in MH-678. Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava (Službeni glasnik BiH 71/12,
ispravka 64/13; the Ispravka, applied in `corpus/`, touches only čl. 3 and 7; no official consolidation), one act of
one date.

čl. 1 st. 2: "Proizvođač medicinskog sredstva je pravna osoba koja je ovlaštena i odgovorna za proizvodnju, razvoj,
kontrolu kvaliteta, pakovanje i označavanje medicinskih sredstava bez obzira da li je medicinsko sredstvo samo
proizvelo ili ga je u njegovo ime proizvela treća osoba."
čl. 4 st. 6: "Rješenje o upisu u Registar proizvođača medicinskih sredstava izdaje se na period od 5 godina i izdaje
se samo za proizvođače sa sjedištem (mjestom proizvodnje) na teritoriji BiH."
čl. 6 st. 1: "Promet medicinskih sredstva na veliko obuhvata nabavu, skladištenje, prevoz i prodaju medicinskih
sredstava, uključujući uvoz i izvoz."
čl. 8 st. 1: "Promet medicinskih sredstava na veliko mogu obavljati: a) pravne osobe koje imaju rješenje koje je
izdala Agencija o upisu u Registar veletrgovaca medicinskih sredstava; b) proizvođači medicinskih sredstava sa
sjedištem u BiH za ona medicinska sredstava koja proizvode i koja su upisana u Registar medicinskih sredstava."
čl. 12: "Medicinska sredstva se ne mogu prometovati, niti plasirati na tržište: a) ako nisu upisana u Registar
medicinskih sredstava; b) ako su proizvedena od strane pravne osobe koja nije upisana u Registar proizvođača
medicinskih sredstava; c) ako nemaju odgovarajuću dokumentaciju o kvalitetu; d) ako nisu označena po odredbama ovog
Pravilnika; e) ako im je istekao rok upotrebe označen na pakovanju ili je utvrđena neispravnost u pogledu njihovog
propisanog kvaliteta."
čl. 13 st. 1: "Medicinska sredstva za koja je izdato rješenje o upisu u Registar medicinskih sredstava, uvoze se bez
posebne saglasnosti Agencije." St. 6: "Ako uvoz ne obavlja nositelj rješenja o upisu u Registar medicinskih sredstava,
uvoznik se obavezuje da od nositelja rješenja o upisu u Registar medicinskih sredstava ili proizvođača medicinskih
sredstava pribavi pisanu izjavu o saglasnosti za uvoz registriranog medicinskog sredstva i priloži nadležnoj carinskoj
ispostavi."

The reading the proof rests on. čl. 13 st. 1 is read as a permission to import a registered device (the present
passive of the act, "uvoze se", states what is done lawfully, as its st. 2 "mogu se uvoziti samo uz saglasnost" does
for unregistered ones), not only as a release from the Agency's consent with every bar of čl. 12 still standing. Read
the second way, it permits nothing and the conflict falls away; but then no device made abroad could be imported,
sold or placed on the market in BiH, though the registration of devices of foreign manufacturers through their
representatives in BiH is provided for (Pravilnik o medicinskim sredstvima 4/10 čl. 65 st. 5: "pravna osoba koja
zastupa stranog proizvođača i ima sjedište u BiH", and st. 8: "Upisom medicinskih sredstava u Registar podnositelj
zahtjeva stječe pravo njihovog plasiranja na tržištu") and st. 6 regulates the import of a registered device with the
consent of its "proizvođača". The bars of čl. 12 that concern the device itself (tač. c, d, e: quality documentation,
labelling, expiry and defects) are kept as exceptions to the permission, to stay on the safe side: the witness
meets them all, so the collision does not rest on reading st. 1 against them.

Modelling choices.
* Situation: one act of trade in a medical device: whether it is an import; whether the device is entered in the
  register of medical devices; whether its manufacturer (čl. 1 st. 2) is entered in the Registar proizvođača and is
  seated (place of production) in BiH; who imports (a registered wholesaler, čl. 8 st. 1 tač. a; the registration
  holder or one with the written consent of the holder or the manufacturer, st. 6); the device's quality documentation,
  labelling, expiry. Conduct: whether the import (the act of trade) is carried out.
* The import by a registered wholesaler (čl. 8 st. 1 tač. a) with the consent of st. 6 is written into the permission
  as a condition (safe side: the act lets only those trade at wholesale, and st. 6 binds the importer).
* čl. 4 st. 6 is the predicate `RegisterLawful`: only manufacturers seated in BiH are entered. The general theorem
  `collide_of_foreign` uses it: every lawful import of a registered device of a manufacturer seated abroad collides.
* Priority: one act, rank and legal order; neither rule's conditions lie inside the other's (a domestic sale of a
  device of an unregistered maker falls under čl. 12 tač. b only; an import of a registered device of a registered
  BiH maker under čl. 13 st. 1 only); no clause orders them: `unsettled_within_act_of_incomparable`.
-/

namespace BihLaw.Findings.Bih0589

open BihLaw

/-- One act of trade in a medical device (71/12 čl. 6 st. 1: wholesale trade includes import). -/
structure Trade where
  /-- The act of trade is an import into BiH (čl. 6 st. 1, čl. 13). -/
  isImport : Bool
  /-- The device is entered in the Registar medicinskih sredstava (čl. 12 tač. a, čl. 13 st. 1). -/
  registeredDevice : Bool
  /-- The manufacturer (čl. 1 st. 2) is entered in the Registar proizvođača medicinskih sredstava (čl. 12 tač. b). -/
  manufacturerRegistered : Bool
  /-- The manufacturer is seated, with its place of production, in BiH (čl. 4 st. 6). -/
  manufacturerSeatBiH : Bool
  /-- The importer is a legal person entered in the Agency's register of wholesalers (čl. 8 st. 1 tač. a). -/
  importerRegisteredWholesaler : Bool
  /-- The importer is the holder of the decision on the device's registration, or holds the written consent of the
  holder or of the manufacturer (čl. 13 st. 6). -/
  holderOrConsent : Bool
  /-- The device has the proper quality documentation (čl. 12 tač. c). -/
  qualityDocs : Bool
  /-- The device is labelled under the rulebook (čl. 12 tač. d). -/
  labelled : Bool
  /-- Its shelf life has expired or a defect in its prescribed quality has been found (čl. 12 tač. e). -/
  expiredOrDefective : Bool
  deriving Repr

/-- Whether the act of trade (the import) is carried out. -/
structure Conduct where
  carriedOut : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava",
    gazette := "Službeni glasnik BiH 71/12, ispravka 64/13", article }

/-- čl. 4 st. 6: the Registar proizvođača admits only manufacturers seated (place of production) in BiH. -/
def RegisterLawful (t : Trade) : Prop := t.manufacturerRegistered = true → t.manufacturerSeatBiH = true

/-- čl. 12 tač. c: "ako nemaju odgovarajuću dokumentaciju o kvalitetu". -/
def noQualityDocs : Exception Trade := { source := src "čl. 12 tač. c", holds := fun t => t.qualityDocs = false }
/-- čl. 12 tač. d: "ako nisu označena po odredbama ovog Pravilnika". -/
def notLabelled : Exception Trade := { source := src "čl. 12 tač. d", holds := fun t => t.labelled = false }
/-- čl. 12 tač. e: "ako im je istekao rok upotrebe … ili je utvrđena neispravnost". -/
def expired : Exception Trade := { source := src "čl. 12 tač. e", holds := fun t => t.expiredOrDefective = true }

/-- čl. 13 st. 1 (quoted in the module header), with st. 6 and čl. 8 st. 1 tač. a.

Conditions encoded: an import; the device entered in the register of medical devices; the importer a registered
wholesaler (čl. 8 st. 1 tač. a); the importer the registration holder or with the written consent of the holder or the
manufacturer (st. 6). Exceptions (safe side): the device-related bars of čl. 12 tač. c, d, e. Allowed: the import. -/
def importRegistered : Norm Trade Conduct :=
  { source := src "čl. 13 st. 1 (with st. 6, čl. 8 st. 1 tač. a)"
    scope := fun t => t.isImport = true ∧ t.registeredDevice = true ∧ t.importerRegisteredWholesaler = true ∧
      t.holderOrConsent = true
    exceptions := [noQualityDocs, notLabelled, expired]
    deontic := .permission fun _ c => c.carriedOut = true }

/-- čl. 12 tač. b (quoted in the module header), with čl. 6 st. 1 (import is wholesale trade).

Conditions encoded: a medical device made by a legal person (the manufacturer, čl. 1 st. 2) not entered in the
Registar proizvođača; any trade or placing on the market, import included. Compliant: the act of trade is not
carried out. -/
def noTradeUnregisteredMaker : Norm Trade Conduct :=
  { source := src "čl. 12 tač. b (with čl. 6 st. 1)"
    scope := fun t => t.manufacturerRegistered = false
    deontic := .duty fun _ c => c.carriedOut = false }

/-- Witness: a wholesaler entered in the Agency's register imports infusion sets made in Germany by a German
manufacturer, entered in the register of medical devices on the application of the manufacturer's representative in
BiH, with the representative's written consent; the sets have their quality documentation, are labelled and in date.
The German manufacturer is not (and by čl. 4 st. 6 cannot be) entered in the Registar proizvođača. -/
def witness : Trade :=
  { isImport := true, registeredDevice := true, manufacturerRegistered := false, manufacturerSeatBiH := false,
    importerRegisteredWholesaler := true, holderOrConsent := true, qualityDocs := true, labelled := true,
    expiredOrDefective := false }

theorem witness_lawful_register : RegisterLawful witness := fun h => Bool.noConfusion h

/-- The permission governs an import of a registered device by a registered wholesaler with the holder's or
manufacturer's consent, when the device meets tač. c, d, e. -/
theorem permission_applies_of (t : Trade) (hi : t.isImport = true) (hr : t.registeredDevice = true)
    (hw : t.importerRegisteredWholesaler = true) (hc : t.holderOrConsent = true)
    (hq : t.qualityDocs = true) (hl : t.labelled = true) (he : t.expiredOrDefective = false) :
    importRegistered.applies t := by
  refine ⟨⟨hi, hr, hw, hc⟩, ?_⟩
  intro e hm
  simp only [importRegistered, List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl | rfl
  · show ¬ t.qualityDocs = false; rw [hq]; exact fun h => Bool.noConfusion h
  · show ¬ t.labelled = false; rw [hl]; exact fun h => Bool.noConfusion h
  · show ¬ t.expiredOrDefective = true; rw [he]; exact fun h => Bool.noConfusion h

/-- Every such import of a device whose manufacturer is seated abroad collides: by čl. 4 st. 6 that manufacturer is
not entered in the Registar proizvođača, so čl. 12 tač. b forbids the import that čl. 13 st. 1 allows. -/
theorem collide_of_foreign (t : Trade) (hreg : RegisterLawful t) (hf : t.manufacturerSeatBiH = false)
    (hi : t.isImport = true) (hr : t.registeredDevice = true)
    (hw : t.importerRegisteredWholesaler = true) (hc : t.holderOrConsent = true)
    (hq : t.qualityDocs = true) (hl : t.labelled = true) (he : t.expiredOrDefective = false) :
    Collide importRegistered noTradeUnregisteredMaker t := by
  have hm : t.manufacturerRegistered = false := by
    cases h : t.manufacturerRegistered with
    | false => rfl
    | true => have := hreg h; rw [hf] at this; exact Bool.noConfusion this
  exact ⟨permission_applies_of t hi hr hw hc hq hl he, Norm.applies_of_no_exceptions rfl hm,
    ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

theorem collide : Collide importRegistered noTradeUnregisteredMaker witness :=
  collide_of_foreign witness witness_lawful_register rfl rfl rfl rfl rfl rfl rfl rfl

/-- A domestic sale of a device of an unregistered maker: under čl. 12 tač. b, not under čl. 13 st. 1. -/
def domesticSale : Trade := { witness with isImport := false }

/-- An import of a registered device of a registered manufacturer seated in BiH: under čl. 13 st. 1, not under
čl. 12 tač. b. -/
def domesticMakerImport : Trade := { witness with manufacturerRegistered := true, manufacturerSeatBiH := true }

theorem not_moreSpecific_permission : ¬ MoreSpecific importRegistered noTradeUnregisteredMaker :=
  not_moreSpecific_of (t := domesticMakerImport) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h)

theorem not_moreSpecific_prohibition : ¬ MoreSpecific noTradeUnregisteredMaker importRegistered :=
  not_moreSpecific_of (t := domesticSale) rfl (fun h => Bool.noConfusion h.1)

/-- The witness in words: a registered wholesaler imports registered infusion sets made by a German manufacturer, with
the consent of its BiH representative, who registered them. čl. 13 st. 1 lets registered devices be imported without
the Agency's consent (read as a permission, see the module header), and st. 6 regulates exactly this import by someone
other than the holder; čl. 12 tač. b forbids trade in, and placing on the market of, devices made by a legal person not
entered in the Registar proizvođača, which čl. 4 st. 6 opens only to manufacturers seated in BiH, and čl. 6 st. 1 counts
import as trade. One act allows the import and forbids it. Neither rule's conditions lie inside the other's, both are
of one act (no *lex posterior*) and no clause orders them: no reconciling rule decides. -/
theorem conflict : GenuineConflict importRegistered noTradeUnregisteredMaker :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl not_moreSpecific_permission not_moreSpecific_prohibition
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: a device of a manufacturer entered in the Registar proizvođača (seated in BiH): tač. b does not govern,
nothing collides. -/
theorem no_collision_registered_maker (t : Trade) (h : t.manufacturerRegistered = true) :
    ¬ Collide importRegistered noTradeUnregisteredMaker t := by
  intro ⟨_, ⟨hb, _⟩, _⟩
  have hb' : t.manufacturerRegistered = false := hb
  rw [h] at hb'
  exact Bool.noConfusion hb'

/-- Control: an expired device: the permission is defeated (čl. 12 tač. e, kept as its exception); nothing collides. -/
theorem no_collision_expired (t : Trade) (h : t.expiredOrDefective = true) :
    ¬ Collide importRegistered noTradeUnregisteredMaker t :=
  not_collide_of_defeated_left ⟨expired, by simp [importRegistered], h⟩

end BihLaw.Findings.Bih0589
