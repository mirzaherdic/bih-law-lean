import BihLaw.Core

/-!
# BIH-0029: who appoints cantonal and municipal judges in the FBiH Constitution

čl. IV.C.4 st. 4, added by Amendment LVIII (22/02) and changed by Amendment CIII (Službene
novine FBiH 20/04), has the High Judicial and Prosecutorial Council **of BiH**, a state-level
body, appoint, discipline and dismiss all judges in the Federation except judges of the
Constitutional Court of the Federation. CIII left
čl. V.11 item 2 (Amendments LXII, 22/02, and LXXXIV, 52/02) and čl. VI.7 item 3 (Amendment LXIII,
22/02) giving the same acts for cantonal and municipal judges to the 'Visoko sudsko i tužilačko
vijeće **Federacije**'. Amendment CXXIII (79/22) later put the Council of BiH into čl. IV.C.6
st. 1 for Supreme Court judges, but not into čl. V.11 or VI.7. (Amendment order from the source's
footnotes; see the finding.)
-/

namespace BihLaw.Findings.Bih0029

/-- The courts of the Federation (FBiH Constitution čl. IV.C.1: Federation courts, cantonal
courts of čl. V.11 and municipal courts of čl. VI.7). -/
inductive Court where
  | constitutional
  | supreme
  | cantonal
  | municipal
  deriving Repr, DecidableEq

/-- The appointment of a judge (including a court president). -/
structure Appointment where
  court : Court
  /-- The court is a court in the Federation. -/
  inFederation : Bool
  deriving Repr

/-- The body that selects and appoints the judge. The two councils are named as different
bodies: one 'Bosne i Hercegovine, kao tijelo na državnom nivou' composed under a law at the level
of BiH (čl. IV.C.4 st. 4), the other 'Federacije', set up by the 'zakon kojim se osniva Visoko
sudsko i tužilačko vijeće Federacije' (čl. IV.C.6). -/
inductive Body where
  | hjpcBiH
  | hjpcFederation
  | other
  deriving Repr, DecidableEq

def fbihConstitution (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- čl. IV.C.4 st. 4 (printed '4)'): "Visoko sudsko i tužilačko vijeće Bosne i Hercegovine, kao
tijelo na državnom nivou, osigurava samostalnost … sudova … u Federaciji. Nadležnosti Visokog
sudskog i tužilačkog vijeća, između ostalog, uključuju imenovanje, vođenje disciplinskog postupka
protiv i smjenjivanja sudija, osim sudija Ustavnog suda Federacije …"

Conditions encoded: the court is in the Federation, and it is not the Constitutional Court (the
only exception the paragraph names). The appointing body is the Council of BiH. -/
def hjpcBiHAppoints : Duty Appointment Body :=
  fixes (fbihConstitution "čl. IV.C.4 st. 4")
    (fun s => s.inFederation = true ∧ s.court ≠ .constitutional) .hjpcBiH

/-- čl. V.11 item 2: "Sudije kantonalnih sudova, uključujući i predsjednike sudova, odabira,
imenuje, provodi disciplinski postupak protiv i smjenjuje Visoko sudsko i tužilačko vijeće
Federacije u skladu sa zakonom."

Conditions encoded: a judge (or president) of a cantonal court in the Federation. 'U skladu sa
zakonom' governs the procedure, not the body. The appointing body is the Council of the
Federation. -/
def hjpcFederationAppointsCantonal : Duty Appointment Body :=
  fixes (fbihConstitution "čl. V.11 tač. 2")
    (fun s => s.inFederation = true ∧ s.court = .cantonal) .hjpcFederation

/-- čl. VI.7 item 3: "Sudije općinskih sudova, uključujući i predsjednike sudova, odabira,
imenuje, provodi disciplinski postupak protiv i smjenjuje Visoko sudsko i tužilačko vijeće
Federacije u skladu sa zakonom."

Conditions encoded: a judge (or president) of a municipal court in the Federation. The appointing
body is the Council of the Federation. -/
def hjpcFederationAppointsMunicipal : Duty Appointment Body :=
  fixes (fbihConstitution "čl. VI.7 tač. 3")
    (fun s => s.inFederation = true ∧ s.court = .municipal) .hjpcFederation

/-- Witnesses: a judge of a cantonal court in the Federation is to be appointed. It is a court in
the Federation other than the Constitutional Court, so čl. IV.C.4 st. 4 gives the appointment to
the Council of BiH; it is a cantonal court, so čl. V.11 item 2 gives it to the Council of the
Federation. An appointment by either body breaches the other provision. The same holds for a
judge of a municipal court under čl. VI.7 item 3.

MH-267 (cross-check): as `Norm`s of one consolidated act, čl. V.11 item 2 and čl. VI.7 item 3 are
strictly narrower than čl. IV.C.4 st. 4, so by the framework's rules *lex specialis* settles both
collisions in their favour (`BihLaw.Findings.Bih0029CrossCheck.settled_specialis`,
`settled_specialis_municipal`); only with each amendment as its own act, ordered by *lex posterior*,
is the conflict genuine (`genuine_if_amendments_ordered`). The finding is a candidate until that is
decided. -/
theorem conflict :
    DutyConflict hjpcBiHAppoints hjpcFederationAppointsCantonal ∧
    DutyConflict hjpcBiHAppoints hjpcFederationAppointsMunicipal :=
  ⟨fixes_conflict ⟨.cantonal, true⟩ ⟨rfl, by decide⟩ ⟨rfl, rfl⟩ (by decide),
   fixes_conflict ⟨.municipal, true⟩ ⟨rfl, by decide⟩ ⟨rfl, rfl⟩ (by decide)⟩

end BihLaw.Findings.Bih0029
