import BihLaw.Findings.Bih4047

/-!
# BIH-4171: a patient's health data asked for by the chamber: the federal health care law and the federal records law

Formalized in MH-3668. The federal twin of BIH-4047 and BIH-4048: the situation type, čl. 63 st. 5 (`secrecy`), čl. 138 st. 5 compared whole (`federalDisclosure`) and the witness are those of `BihLaw/Findings/Bih4047.lean`.

* FBiH Zakon o zdravstvenoj zaštiti (46/10, in force 10. 8. 2010; 75/13 did not change the article) čl. 138 st. 1: 'Zdravstveni radnici dužni su čuvati kao profesionalnu tajnu sve što znaju o zdravstvenom stanju pacijenta.' St. 2: so are 'drugi radnici u zdravstvu', students and pupils. St. 5: 'Izuzetno od odredbe
  stava 3. ovog člana, lica iz st. 1. i 2. ovog člana obavezna su podatke o zdravstvenom stanju pacijenta saopštiti na zahtjev nadležnog ministarstva zdravstva, drugih organa državne uprave u skladu sa posebnim propisima, nadležne komore ili u krivičnom, odnosno parničnom postupku, kada su pozvani u svojstvu svjedoka, …'
* FBiH Zakon o evidencijama u oblasti zdravstva (37/12, in force 11. 5. 2012) čl. 63 st. 5: 'Dužnosti čuvanja tajnosti podataka nadležni zdravstveni radnici i zdravstveni saradnici mogu biti oslobođeni samo na osnovu … pristanka pacijenta ili na zahtjev tužilaštva, odnosno suda u sudskom postupku u skladu sa … Zakonom o pravima, obavezama i
  odgovornostima pacijenata'.

**Priority: the result depends on how the two are compared, and no words decide.**
* Each compared whole: čl. 138 st. 5 reaches all a worker knows, also what is in no document, and staff who are neither health workers nor associates; čl. 63 reaches the data of the documentation, whoever asks. The conditions cross, and the later records law prevails (`settled_if_compared_whole`).
* Compared for the data both govern, those in the documentation, held by a health worker or associate: čl. 63 st. 5 covers a request by anybody, čl. 138 st. 5 only those of the list. The earlier rule is the special one, the later the general one, and nothing settles the pair (`conflict`).
For the first: the wider field of čl. 138 is real ('sve što znaju'), so the earlier rule keeps cases of its own. For the second: the fact in dispute is who asks, and on that čl. 138 names the chamber and čl. 63 does not.

**Other readings that remove the collision**, as in BIH-4047: 'u skladu sa posebnim propisima' also covers the chamber (`no_collision_if_special_rule_for_all`); the chamber is a 'drugi organ kada je to propisano zakonom' of the patients' law (40/10) čl. 35 st. 1, to which čl. 63 st. 5 refers (`no_collision_if_chamber_is_body`). For the second
speaks that the federal law has the chambers issue and take away licences 'po službenoj dužnosti' (46/10 čl. 222) and speaks of their 'javna ovlašćenja' (čl. 223); against it, that they are 'strukovna udruženja' with the status of a legal person (čl. 221).

**Doctors.** The later Zakon o liječništvu (56/13) čl. 44 st. 2 has a doctor show the documentation to the chamber 'u skladu sa posebnim propisima'; it stands as an exception of `secrecy`, so the witness is a nurse. The later law on nurses (43/13) čl. 35 binds the nurse to secrecy and has no rule on requests.

**The ministry** is not the witness: for its requests čl. 62 st. 2 and 3 of the records law are a later rule of their own.
-/

namespace BihLaw.Findings.Bih4171

open BihLaw BihLaw.Findings.Bih4047

/-- 46/10 čl. 138 st. 5 (quoted above) for the data that both laws govern: data in the medical documentation, held by a health worker or associate. `chamberNeeds` is what the chamber's request needs beyond the chamber being the competent one. -/
def disclosureOfRecords (chamberNeeds : Request → Prop) : Norm Request Act :=
  { source := healthCare "čl. 138 st. 5"
    enacted := 20100810
    scope := fun s => (s.worker ≠ .otherStaff ∧ s.inDocumentation = true) ∧ Listed chamberNeeds s
    deontic := .duty fun _ a => a = .handOver }

/-- Witness (`Bih4047.witness`): the chamber, looking into a breach of the code of ethics, asks a nurse for the data in the nursing card the nurse wrote. No special regulation gives the chamber these data, the patient has not consented and there are no court proceedings. The health care law has the nurse hand them over; the records law keeps the
nurse bound to secrecy. -/
theorem conflict : GenuineConflict (disclosureOfRecords fun _ => True) secrecy := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨by decide, rfl⟩, Or.inr (Or.inr (Or.inl ⟨rfl, trivial⟩))⟩, secrecy_applies,
    fun _ ⟨h, h'⟩ => Act.noConfusion (h.symm.trans h')⟩, ?_⟩
  refine unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ h => h.1, { witness with requester := .someoneElse }, ⟨by decide, rfl⟩, ?_⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩
  intro h
  rcases h.2 with h | h | h | h <;> simp [witness] at h

/-- Control: compared whole, the two collide in the same case, but their conditions cross and the later records law prevails. -/
theorem settled_if_compared_whole : Collide federalDisclosure secrecy witness ∧ Settled secrecy federalDisclosure := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl (Or.inr (Or.inr (Or.inl ⟨rfl, trivial⟩))), secrecy_applies,
    fun _ ⟨h, h'⟩ => Act.noConfusion (h.symm.trans h')⟩, ⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    have h' := h.2.2.1 { witness with inDocumentation := false } (Or.inr (Or.inr (Or.inl ⟨rfl, trivial⟩)))
    exact Bool.noConfusion h'.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express => exact h.elim id fun h => h.1

/-- Control: if 'u skladu sa posebnim propisima' covered the chamber too, its bare request would create no duty. -/
theorem no_collision_if_special_rule_for_all (s : Request) (hc : s.requester = .competentChamber) (hr : s.specialRule = false) (hw : s.summonedAsWitness = false) :
    ¬ Collide (disclosureOfRecords fun s => s.specialRule = true) secrecy s := by
  intro ⟨ha, _, _⟩
  rcases ha.1.2 with h | h | h | h <;> simp_all

/-- Control: if the chamber is a body whose request a law provides for, nothing collides. -/
theorem no_collision_if_chamber_is_body (s : Request) (hc : s.requester = .competentChamber) :
    ¬ Collide (disclosureOfRecords fun _ => True) (secrecyWith [chamberAsBody]) s :=
  Bih4047.no_collision_if_chamber_is_body _ s hc

end BihLaw.Findings.Bih4171
