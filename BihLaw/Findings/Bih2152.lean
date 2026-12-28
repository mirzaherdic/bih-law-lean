import BihLaw.Defeasible

/-!
# BIH-2152: a citizen asking for release from the citizenship of the Federation: an extract from the criminal record with the application (rulebook čl. 35 tač. e) vs nobody may demand it from citizens (FBiH Zakon o krivičnom postupku čl. 227 st. 4)

Formalized in MH-1591. Rulebook: Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana
(Službene novine Federacije BiH 85/16, 38/22, 26/25). Laws: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20), an unofficial consolidation in `corpus/`;
Zakon o državljanstvu Federacije Bosne i Hercegovine ("ZD", Službene novine Federacije BiH 34/16).

* Rulebook čl. 35 tač. e: 'Za prestanak državljanstva Federacije na osnovu otpusta, u skladu sa članom 20. Zakona, stranka je dužna uz zahtjev
  priložiti: … e) izvod iz kaznene evidencije izdat od nadležnog organa koji vodi tu evidenciju prema mjestu rođenja lica (uvjerenje o nekažnjavanju),
  a ako je osuđen na kaznu zatvora u Federaciji - da je ta kazna izdržana;'
* ZD čl. 20: release 'Državljaninu Federacije', with the condition of tač. b (no criminal proceedings, or the prison sentence served).
* ZD čl. 48 st. 1: the minister 'donosi propis kojim se uređuju postupak, dokazna sredstva i način upisa državljanstva …'.
* ZKP čl. 227 st. 4: 'Niko nema pravo tražiti od građana da podnose dokaze o svojoj osuđivanosti, odnosno neosuđivanosti.'
* ZKP čl. 227 st. 3: 'Građanima se, na njihov zahtjev, mogu davati podaci o njihovoj osuđivanosti ili neosuđivanosti ako su im ti podaci potrebni
  radi ostvarivanja njihovih prava.'

**Whom 'Niko nema pravo tražiti od građana' binds.** Decided once for BIH-2149 to 2152: everybody, public bodies and private persons alike, also
outside criminal proceedings. The word is 'niko'. St. 1 and 2 deal with courts and state bodies and st. 3 with citizens who need the data for their
rights, so the article governs the use of the record outside the proceedings, and st. 5 makes it a special rule also against the law on access to
information. The narrow reading, a rule only for those who act in criminal proceedings (ZKP čl. 1), is **not** taken; on it nothing collides
(`no_conflict_if_only_proceedings`). What is forbidden is to *demand* that a citizen *submit* the proof ('tražiti … da podnose dokaze'). Asking for
no conviction as a condition is not touched, nor is a citizen who obtains the certificate (st. 3) and hands it in unasked.

**Shape.** What the party 'dužna je uz zahtjev priložiti' the ministry may demand of it. The law gives that right to nobody. A permission to demand against a
prohibition; the ministry honours both by not demanding (`both_can_be_met`).

**Does ZD čl. 48 cover the extract?** It lets the minister regulate the 'dokazna sredstva' in general. It names no proof of convictions and no departure from
the ZKP, and ZD čl. 20 states the condition without saying how the party proves it. A bylaw made under it stays bound by other laws. On the reading **not**
taken, that čl. 48 is a later special basis which takes the case out of the ZKP, nothing collides (`no_conflict_if_delegated`).

**Priority.** One legal order, a bylaw against a law: the law prevails (`law_prevails`), which does not settle the pair but makes the point of the
rulebook unlawful where they collide.
-/

namespace BihLaw.Findings.Bih2152

/-- An application for release from the citizenship of the Federation, always made by a citizen (ZD čl. 20). -/
structure Application where
  /-- 18 or older (ZD čl. 20 tač. a); children are released under čl. 21, with other enclosures -/
  adult : Bool
  /-- lives on the territory of the Federation (ZD čl. 20) -/
  livesInFederation : Bool
  /-- the extract from the criminal record is not enclosed -/
  extractMissing : Bool
  deriving Repr

inductive Handling where
  | demandsExtract
  | doesNotDemand
  deriving DecidableEq, Repr

def rulebookSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana",
    gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25", article := "čl. 35 tač. e" }

def zkpSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article := "čl. 227 st. 4" }

/-- Rulebook čl. 35 tač. e (quoted above). Conditions: an application for release under ZD čl. 20 (18 or older, living in the Federation; the
second condition added in MH-1927); the extract is missing. Allowed: demanding it. -/
def mayDemand : Norm Application Handling :=
  { source := rulebookSource
    scope := fun s => s.adult = true ∧ s.livesInFederation = true ∧ s.extractMissing = true
    deontic := .permission fun _ h => h = .demandsExtract }

/-- ZKP čl. 227 st. 4 (quoted above). Conditions: a citizen, as every applicant here is; `bindsAll` is the reading of 'niko'. Compliant: the extract is
not demanded. -/
def noDemand (bindsAll : Prop) : Norm Application Handling :=
  { source := zkpSource
    scope := fun _ => bindsAll
    deontic := .duty fun _ h => h ≠ .demandsExtract }

def witness : Application := { adult := true, livesInFederation := true, extractMissing := true }

/-- The witness in words: an adult citizen of the Federation asks for release and encloses everything but the extract. The rulebook makes it an obligatory
enclosure, so the ministry may demand it; the law gives nobody the right to. -/
theorem conflict : GenuineConflict mayDemand (noDemand True) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, .demandsExtract, rfl, fun h => h rfl⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- *Lex superior*: the law is the norm to apply. -/
theorem law_prevails : Prevails (noDemand True) mayDemand witness :=
  (superior_beats_posterior (a := noDemand True) (b := mayDemand) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl trivial) (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩)).2

/-! ## Controls -/

/-- The ministry can honour both by not demanding the extract. -/
theorem both_can_be_met : ∃ h : Handling, h ≠ .demandsExtract := ⟨.doesNotDemand, fun h => Handling.noConfusion h⟩

/-- The reading not taken: čl. 227 st. 4 binds only those who act in criminal proceedings. -/
theorem no_conflict_if_only_proceedings : ¬ GenuineConflict mayDemand (noDemand False) :=
  fun ⟨_, h, _⟩ => h.2.1.1

/-- ZKP čl. 227 st. 4 if ZD čl. 48 took the evidence in citizenship matters out of it. -/
def noDemandUnlessDelegated : Norm Application Handling :=
  { noDemand True with
    exceptions := [{ source := { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
                                 gazette := "Službene novine Federacije BiH 34/16", article := "čl. 48 st. 1" }
                     holds := mayDemand.scope }] }

theorem no_conflict_if_delegated : ¬ GenuineConflict mayDemand noDemandUnlessDelegated :=
  fun ⟨_, h, _⟩ => h.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1

end BihLaw.Findings.Bih2152
