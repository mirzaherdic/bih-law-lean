import BihLaw.Defeasible

/-!
# BIH-1902, second formalization (MH-1730): certificate of a reported loss for a foreigner without lawful residence

Written without sight of the first module. Texts read in `corpus/`: Zakon o strancima čl. 1–6, 13, 14, 41–47, 106, 112–114, 144;
Pravilnik o putnom listu za stranca (65/16, whole).

* **Law**, čl. 45 st. 4: "Organ kojem je prijavljena činjenica iz stava (3) ovog člana izdaje strancu potvrdu o prijavi gubitka,
  uništenja ili drugačijeg nestanka putne isprave za stranca." The fact of st. 3 is the loss of a 'putna isprava za stranca', which
  the travel certificate is (čl. 41 tač. b); it is reported to the Service, the police or, abroad, a mission.
* **Rulebook**, čl. 8 st. 1: "Nadležna organizaciona jedinica Službe, nakon što utvrdi identitet stranca, zakonitost njegovog boravka
  i istinitost navoda, izdat će strancu "Potvrdu o prijavi gubitka …"".

**The cases overlap.** Čl. 43 st. 1 tač. e of the law gives the travel certificate to a foreigner 'koji je u postupku prisilnog
udaljenja', among them those who entered or stayed unlawfully (čl. 106 st. 1 tač. a, b).

**The rulebook's certificate covers the travel certificate.** Čl. 8 is headed '… neupotrebljivosti putnog lista', follows the report of
čl. 7 st. 1 ('gubitak … putnog lista') and serves until a new one is issued (st. 2 tač. c). Its text says 'putne isprave' and
'stranu putnu ispravu' too, so it also serves a lost foreign passport, which the law's čl. 45 does not concern.

**'Utvrdi zakonitost'** is to find the residence lawful, as 'utvrdi istinitost' is to find the statement true. The other reading, to
look into the residence whatever comes out, is `no_collision_if_only_looked_into`.
-/

namespace BihLaw.Findings.Bih1902CrossCheck

/-- The document whose loss is reported. -/
inductive Document where
  | travelCertificate
  | statelessPersonsDocument
  | foreignPassport
  deriving DecidableEq

/-- Where it is reported (law čl. 45 st. 3, rulebook čl. 7 st. 1). -/
inductive Office where
  | service
  | police
  | mission
  deriving DecidableEq

/-- A foreigner's report that a travel document was lost, destroyed or otherwise disappeared. -/
structure Report where
  document : Document
  office : Office
  identityEstablished : Bool
  residenceLawful : Bool
  statementTrue : Bool

/-- Whether the certificate of the report is issued. -/
inductive Act where
  | issue
  | withhold
  deriving DecidableEq

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o strancima"
    gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23"
    article := article }

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o putnom listu za stranca"
    gazette := "Službeni glasnik BiH 65/16"
    article := article }

/-- Čl. 45 st. 4. Condition: the loss of a travel document for foreigners (čl. 41) was reported to one of the bodies of st. 3. The
law sets no other. -/
def certifyReport : Norm Report Act :=
  { source := law "čl. 45 st. 4"
    scope := fun s => s.document = .travelCertificate ∨ s.document = .statelessPersonsDocument
    deontic := .duty fun _ c => c = .issue }

/-- What čl. 8 st. 1 asks to be established first. -/
def Established (s : Report) : Prop :=
  s.identityEstablished = true ∧ s.residenceLawful = true ∧ s.statementTrue = true

/-- Čl. 8 st. 1. Condition: a report at the Service of the loss of a travel certificate or a foreign passport (čl. 7 st. 1 and 2).
Content: the certificate is issued once the three points are established, and not without them. -/
def certifyOnceEstablished : Norm Report Act :=
  { source := rulebook "čl. 8 st. 1"
    scope := fun s => s.office = .service ∧ (s.document = .travelCertificate ∨ s.document = .foreignPassport)
    deontic := .duty fun s c => c = .issue ↔ Established s }

/-- A bylaw against a law, and neither text gives way. -/
theorem unsettled : ¬ Settled certifyReport certifyOnceEstablished ∧ ¬ Settled certifyOnceEstablished certifyReport :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- They collide on every travel certificate reported lost to the Service by a foreigner whose residence is not lawful. -/
theorem conflict_everywhere (s : Report) (hd : s.document = .travelCertificate) (ho : s.office = .service)
    (hl : s.residenceLawful = false) : GenuineConflictAt certifyReport certifyOnceEstablished s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl (Or.inl hd), Norm.applies_of_no_exceptions rfl ⟨ho, Or.inl hd⟩, ?_⟩, unsettled⟩
  intro c ⟨h1, h2⟩
  have h := (h2.1 h1).2.1
  rw [hl] at h
  cases h

/-- A foreigner under forced removal, whose stay is unlawful, truthfully reports to the Service the loss of the travel certificate
issued for the removal. Their identity is known. -/
def witness : Report :=
  { document := .travelCertificate, office := .service, identityEstablished := true, residenceLawful := false, statementTrue := true }

/-- **Čl. 8 st. 1 of the rulebook against čl. 45 st. 4 of the law.** In the witness the law has the Service certify the report; the
rulebook has it certify only a foreigner found to reside lawfully. -/
theorem conflict : GenuineConflict certifyReport certifyOnceEstablished :=
  ⟨witness, conflict_everywhere witness rfl rfl rfl⟩

/-! ## Controls -/

/-- For a lawful resident with known identity and a true statement both ask for the certificate. -/
theorem no_collision_when_established (s : Report) (h : Established s) : ¬ Collide certifyReport certifyOnceEstablished s :=
  fun hc => hc.2.2 .issue ⟨rfl, ⟨fun _ => h, fun _ => rfl⟩⟩

/-- The reading not adopted: the Service looks into the residence and certifies the report whatever it finds. -/
theorem no_collision_if_only_looked_into (s : Report) :
    ¬ Collide certifyReport { certifyOnceEstablished with deontic := .duty fun _ c => c = .issue } s :=
  fun hc => hc.2.2 .issue ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1902CrossCheck
