import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0414: the federal inspection takes over a failing cantonal inspection's federal inspection tasks at once (Zakon o organizaciji organa uprave čl. 134 st. 1) vs a federal body executes a canton's federal tasks only on the Government's decision (čl. 85 st. 3); the cantonal–municipal pair likewise (čl. 136 with čl. 134 st. 1 vs čl. 88 st. 1)

Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 35/05),
as published (no amending act found, MH-513). Rejected candidate, proved here (MH-523).

A federal law entrusts certain inspection tasks to the cantonal inspection (čl. 133 st. 2); the federal
inspection finds that the cantonal inspection does not perform them, or performs them improperly. čl. 134
st. 1: the federal inspection informs the cantonal government and asks it to act, 'a do početka rada
kantonalne inspekcije, taj inspekcijski nadzor vršit će federalna inspekcija': the federal inspection
performs the inspection itself until the cantonal inspection starts, with no decision of anyone. The
general federal–cantonal rule of the same act (čl. 85) lets a federal body perform a cantonal body's
federal tasks only on a decision of the Government (st. 3), after a warning, a persisting failure and a
risk of serious harm (st. 1–2); read with čl. 5 st. 2 and čl. 4 st. 2, st. 3 says a contrario that without
that decision the federal body does not take over. Inspections are organised within the bodies of
administration (čl. 18 st. 2), so a federal inspection taking over is a federal body performing a
cantonal body's task, and both articles govern the case (`collide`).

The collision is settled. čl. 134 governs only inspection tasks that a federal law entrusts to the
cantonal inspection; čl. 85 st. 3 governs every federal task of every cantonal body. In one act, with no
clause on priority, the narrower rule prevails (`settled`): for inspection the act chose an immediate
takeover, and the Government's decision remains the rule for the other federal tasks. The same holds
one level down: čl. 136 applies čl. 133 and 134 'analogno' to the cantonal inspection and the municipal or
city inspection, against the cantonal government's power to order a cantonal body to take over a
municipal body's tasks (čl. 88 st. 1), which a contrario excludes a takeover without that order
(`settled_cantonal`). The costs do not collide: the canton (čl. 86 st. 1) and the cantonal body 'u čiju
nadležnost spada taj inspekcijski nadzor' (čl. 134 st. 2), which the canton's budget funds (čl. 107 st. 1
tač. 2), are not two different payers.

Modelling choices. The situation type is a federal (or cantonal) law's task that the law entrusts to a
body of the lower level, in a case where the Government of the Federation (or the cantonal government)
has made no decision or order under čl. 85 st. 3 (čl. 88 st. 1): with one, the a contrario rule does not
govern and nothing collides. That restriction is in the type, so it applies to both norms alike. Conduct:
whether the higher-level body (its inspection) performs the task itself.
-/

namespace BihLaw.Findings.Bih0414

/-- A task that a federal (cantonal) law entrusts to a body of the lower level, with no decision of the
Government of the Federation under čl. 85 st. 3 (no order of the cantonal government under čl. 88 st. 1). -/
structure Case where
  /-- The task is inspection that the law entrusts to the lower level's inspection ('poslove inspekcijskog
  nadzora na provođenju federalnog zakona vrši kantonalna inspekcija', čl. 133 st. 2; čl. 136). -/
  inspection : Bool
  /-- The higher inspection has found that the lower inspection 'ne vrši, ili nepravilno vrši' it
  (čl. 134 st. 1). -/
  fails : Bool
  /-- The lower inspection has started to perform it ('do početka rada kantonalne inspekcije'). -/
  resumed : Bool
  deriving Repr

def source (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05", article }

/-- čl. 134 st. 1: "Ako federalna inspekcija utvrdi da kantonalna inspekcija ne vrši, ili nepravilno vrši
inspekcijski nadzor iz stava 2. član 133. ovog Zakona, u tom slučaju federalna inspekcija obavezna je sa
tim upoznati vladu kantona i tražiti preduzimanje odgovarajućih mjera kako bi kantonalna inspekcija
vršila taj nadzor, a do početka rada kantonalne inspekcije, taj inspekcijski nadzor vršit će federalna
inspekcija." With čl. 133 st. 2: "Saradnja i stručna pomoć iz stava 1. ovog člana obavezno se ostvaruje u
onim pitanjima u kojima je federalnim zakonom predviđeno da određene poslove inspekcijskog nadzora na
provođenju federalnog zakona vrši kantonalna inspekcija."

Conditions encoded: inspection entrusted by federal law to the cantonal inspection, the failure found,
the cantonal inspection not yet working. Compliant: the federal inspection performs it. -/
def inspectionTakeover : Norm Case Bool :=
  { source := source "čl. 134 st. 1"
    scope := fun s => s.inspection = true ∧ s.fails = true ∧ s.resumed = false
    deontic := .duty fun _ c => c = true }

/-- čl. 85 st. 3 (a contrario), read with čl. 5 st. 2 and čl. 4 st. 2. St. 3: "Vlada Federacije odmah će
obavijestiti vladu kantona, odnosno općinskog načelnika i gradonačelnika radi dogovora o rješavanju
spornog pitanja, odnosno donijet će odluku kojom će narediti nadležnom federalnom organu uprave da
neposredno izvršava federalni propis i međunarodni ugovor, dok te poslove ne počne obavljati nadležni
kantonalni, odnosno općinski, ili gradski organ uprave." čl. 5 st. 2: "Kantonalni, općinski i gradski
organi nadležni su da obavljaju i upravne i stručne poslove koji se federalnim, odnosno kantonalnim
zakonom delegiraju ili prenesu na kanton, općinu, odnosno grad." čl. 4 st. 2: "Organi uprave poslove
uprave iz svoje nadležnosti obavljaju samostalno u granicama ovlaštenja utvrđenih u ustavu, zakonu i
drugim propisima."

Conditions encoded: a federal task delegated to a cantonal body with no decision of the Government
(every `Case`). Compliant: the federal body does not perform it. -/
def onlyByDecision : Norm Case Bool :=
  { source := source "čl. 85 st. 3 (a contrario), with čl. 5 st. 2 and čl. 4 st. 2"
    scope := fun _ => True
    deontic := .duty fun _ c => c = false }

/-- čl. 136 with čl. 134 st. 1: "Odredbe čl. 133. i 134. ovog Zakona analogno se primjenjuju i na odnose
kantonalne inspekcije prema općinskoj, odnosno gradskoj inspekciji, a posebno u pitanjima u kojima je
općinska, odnosno gradska inspekcija kantonalnim zakonom ovlaštena da vrši određene poslove inspekcijskog
nadzora nad provođenjem kantonalnog zakona."

Conditions encoded: as `inspectionTakeover`, one level down. Compliant: the cantonal inspection performs
the municipal inspection's task. -/
def inspectionTakeoverCanton : Norm Case Bool :=
  { source := source "čl. 136, with čl. 134 st. 1"
    scope := fun s => s.inspection = true ∧ s.fails = true ∧ s.resumed = false
    deontic := .duty fun _ c => c = true }

/-- čl. 88 st. 1 (a contrario), read with čl. 5 st. 2 and čl. 4 st. 2: "Ako općinski i gradski organ uprave
i pored mjera iz stava 3. člana 87. ovog Zakona ne izvršavaju kantonalne propise, u tom slučaju vlada
kantona može narediti da nadležni kantonalni organ uprave neposredno preuzme obavljanje tih poslova, dok
općinski i gradski organ uprave ne počne obavljati te poslove."

Conditions encoded: a cantonal task delegated to a municipal or city body with no order of the cantonal
government (every `Case`). Compliant: the cantonal body does not perform it. -/
def onlyByOrder : Norm Case Bool :=
  { source := source "čl. 88 st. 1 (a contrario), with čl. 5 st. 2 and čl. 4 st. 2"
    scope := fun _ => True
    deontic := .duty fun _ c => c = false }

/-- An inspection task entrusted to the lower level, found not performed, not yet resumed. -/
def witness : Case := { inspection := true, fails := true, resumed := false }

/-- Any other delegated task. -/
def otherTask : Case := { inspection := false, fails := true, resumed := false }

theorem collide : Collide inspectionTakeover onlyByDecision witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    fun c ⟨h1, h2⟩ => by subst h1; cases h2⟩

theorem collide_cantonal : Collide inspectionTakeoverCanton onlyByOrder witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    fun c ⟨h1, h2⟩ => by subst h1; cases h2⟩

/-- čl. 134 st. 1 is strictly narrower: any other delegated task falls under čl. 85 st. 3 only. -/
theorem more_specific : MoreSpecific inspectionTakeover onlyByDecision :=
  ⟨fun _ _ => trivial, ⟨otherTask, trivial, fun h => Bool.noConfusion h.1⟩⟩

theorem more_specific_cantonal : MoreSpecific inspectionTakeoverCanton onlyByOrder :=
  ⟨fun _ _ => trivial, ⟨otherTask, trivial, fun h => Bool.noConfusion h.1⟩⟩

/-- Same act, rank and legal order, čl. 134 st. 1 strictly narrower, no clause on priority: *lex
specialis* settles the collision for čl. 134 st. 1. The rejection of BIH-0414, proved. -/
theorem settled : Settled inspectionTakeover onlyByDecision :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same one level down: čl. 136 with čl. 134 st. 1 over čl. 88 st. 1. -/
theorem settled_cantonal : Settled inspectionTakeoverCanton onlyByOrder :=
  settled_specialis_within_act rfl rfl rfl more_specific_cantonal
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ∀ s, ¬ GenuineConflictAt inspectionTakeover onlyByDecision s :=
  fun _ => not_genuine_of_settled (.inl settled)

theorem not_genuine_cantonal : ∀ s, ¬ GenuineConflictAt inspectionTakeoverCanton onlyByOrder s :=
  fun _ => not_genuine_of_settled (.inl settled_cantonal)

end BihLaw.Findings.Bih0414
