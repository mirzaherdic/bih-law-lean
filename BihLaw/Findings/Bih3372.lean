import BihLaw.Defeasible

/-!
# BIH-3372: no travel document for a foreigner while a fine or damages are unpaid (state Zakon o strancima čl. 44 st. 1 tač. b) vs the freedom to leave any country (Protocol 4 to the European Convention čl. 2 st. 2, 3)

Formalized in MH-2375. The result rests on one open term. Both norms speak to the Service for Foreigners' Affairs, which decides on the document, so this is a conflict of duties.

**The law on foreigners** (Službeni glasnik BiH 88/15, 34/21, 63/23):
* čl. 41: the travel documents for foreigners are the one for a stateless person and the travel sheet ('putni list za stranca').
* čl. 43 st. 1: the travel sheet is valid for one journey and 'izdaje se strancu: … c) kojem je prestalo državljanstvo BiH, a radi putovanja u inozemstvo'.
* čl. 42 st. 1: 'Putne isprave za lica bez državljanstva izdaju se pod uslovima utvrđenim međunarodnim konvencijama, a putni list za stranca u skladu s ovim zakonom.'
* čl. 44 st. 1: 'Putna isprava za stranca neće se izdati strancu: … b) koji je osuđen na kaznu zatvora ili novčanu kaznu ili mu je izrečena mjera oduzimanja imovinske koristi ili je dužan nadoknaditi štetu, dok kaznu ne izdrži,
  odnosno dok novčanu kaznu ne plati, ili dok ne vrati imovinsku korist, odnosno dok ne nadoknadi štetu'. The size of the debt, the means of the debtor, the danger of flight and the journey do not matter. St. 2: an issued document is taken away.
* čl. 44 st. 4: 'Izuzetno od stava (1) tačka b)' the travel sheet may be issued to a person being removed by force.
* čl. 8 st. 6 to 8, for comparison: the Service may forbid a foreigner to leave where there is a justified suspicion of evading a sentence or a debt, and may keep the documents for at most 30 days. There the law asks for the test čl. 44 leaves out.

**Protocol 4** (Bosnian translation of the Council of Europe), čl. 2 st. 2: 'Svako je slobodan da napusti bilo koju zemlju, uključujući i vlastitu.' St. 3: no restrictions 'osim onih koja su u skladu sa zakonom i koja su nužna u demokratskom
društvu u interesu …' (listed aims, the rights of others among them). English text compared: 'Everyone shall be free to leave any country, including his own'; 'necessary in a democratic society'. The two agree.
Constitution of BiH čl. II st. 2: the rights of the Convention and its protocols 'se direktno primjenjuju u Bosni i Hercegovini. Ovi akti imaju prioritet nad svim ostalim zakonima.' St. 6 binds every authority.

**The restriction.** Withholding the only document with which a person can cross the border is read as a restriction of the freedom to leave. The Court says so of the seizure of a passport (Stamose v. Bulgaria, 29713/05, 27 November 2012, § 30).
The witness has no other document. If only an order to stay were a restriction, nothing would collide (`no_collision_if_refusal_no_restriction`).

**The open term.** Whether the refusal is 'nužna u demokratskom društvu' is for the courts. As in BIH-3337, a fixed ban is presumed neither necessary nor unnecessary: the theorem supposes that for the witness it is not. For this
the Court's judgments speak: securing a debt is a legitimate aim, but an automatic ban until payment, without regard to the debtor's means and the danger to recovery, breached čl. 2 (Riener v. Bulgaria, 46343/99, 23 May 2006, §§ 119, 122 to 128, 130;
Gochev v. Bulgaria, 34383/03, 26 November 2009, §§ 48 to 50, 53, 57). These bans had lasted years; in Stamose (§§ 33 to 35) the length was not decisive. None is about a document for foreigners.

**The conventions of čl. 42 st. 1** (`Reading`). They may displace čl. 44 for stateless persons; none is in `corpus/`. The first witness is therefore a former citizen of BiH, whose travel sheet is issued under this law alone.
The rulebook on the stateless person's document (Pravilnik o putnoj ispravi za lice bez državljanstva, čl. 7 st. 1 tač. d) repeats the ban for that document, so those who apply it do not read čl. 42 as displacing it (`conflict_stateless`).

**The Covenant** čl. 12 st. 2 and 3 gives the same freedom, but is no higher than the law on foreigners, which is later (`Bih3371.covenant_alone_settled`): the finding rests on Protocol 4.
-/

namespace BihLaw.Findings.Bih3372

open BihLaw

inductive Document where
  /-- 'putni list za stranca' -/
  | travelSheet
  /-- 'putna isprava za lice bez državljanstva' -/
  | statelessDocument
  deriving Repr, DecidableEq

/-- A foreigner's request for a travel document. -/
structure Request where
  document : Document
  /-- the conditions of čl. 42 or 43 for this document are met, and no other ground of čl. 44 st. 1 (pending proceedings, public order, security, health) is present -/
  otherwiseEntitled : Bool
  /-- a fine, confiscated gain or damages are unpaid -/
  unpaid : Bool
  /-- a prison sentence is not served -/
  prison : Bool
  /-- the person is being removed from BiH by force -/
  removal : Bool
  /-- the person wants to leave BiH and has no other document to cross the border with -/
  onlyWayOut : Bool
  deriving Repr

inductive Decision where
  | issue
  | refuse
  deriving Repr, DecidableEq

/-- Whether čl. 42 st. 1 gives the international conventions precedence over čl. 44 for stateless persons. -/
inductive Reading where
  | banCoversAll
  | conventionsDisplace
  deriving Repr, DecidableEq

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima", gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article }

def protocolSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Protokol broj 4 uz Konvenciju za zaštitu ljudskih prava i osnovnih sloboda, kojim se osiguravaju određena prava i slobode koje nisu uključene u Konvenciju i Prvi protokol uz nju"
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

/-- `Holds`: refusing this request is necessary in a democratic society for an aim of čl. 2 st. 3. -/
def necessary : OpenTerm Request :=
  { term := "nužna u demokratskom društvu", source := protocolSource "čl. 2 st. 3"
    decidedBy := "the court, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the article lists the aims and leaves the weighing of the restriction against them to the court" }

/-- Čl. 44 st. 1 tač. b (quoted above). Condition: something of the list is unpaid or unserved. Exceptions: removal by force, for the travel sheet (st. 4); on the reading not taken, stateless persons. Compliant: refusing.
In force on 25 November 2015 (88/15, čl. 146). -/
def ban (r : Reading) : Norm Request Decision :=
  { source := lawSource "čl. 44 st. 1 tač. b"
    enacted := 20151125
    scope := fun s => s.unpaid = true ∨ s.prison = true
    exceptions := [
      { source := lawSource "čl. 44 st. 4", holds := fun s => s.removal = true ∧ s.document = .travelSheet },
      { source := lawSource "čl. 42 st. 1", holds := fun s => r = .conventionsDisplace ∧ s.document = .statelessDocument }]
    deontic := .duty fun _ c => c = .refuse }

/-- Protocol 4 čl. 2 st. 2 and 3 (quoted above). Conditions: the document is the person's only way out and nothing else stands against it. Exception: a necessary restriction. Compliant: issuing it. Priority over the laws: Constitution
čl. II st. 2. `inForce` is the day the Protocol entered into force for BiH, before 2015; the corpus does not print it, and the result holds for each such day. -/
def freeToLeave (inForce : Nat) : Norm Request Decision :=
  { source := protocolSource "čl. 2 st. 2, 3"
    enacted := inForce
    scope := fun s => s.onlyWayOut = true ∧ s.otherwiseEntitled = true
    exceptions := [{ source := protocolSource "čl. 2 st. 3", holds := fun s => necessary.Holds s }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun _ c => c = .issue }

/-- A former citizen of BiH asks for a travel sheet for a journey abroad; a fine is unpaid. -/
def witness : Request := { document := .travelSheet, otherwiseEntitled := true, unpaid := true, prison := false, removal := false, onlyWayOut := true }

/-- The same with a stateless person's document. -/
def witnessStateless : Request := { witness with document := .statelessDocument }

theorem unsettled (r : Reading) (d : Nat) (hd : d ≤ 20151125) : ¬ Settled (freeToLeave d) (ban r) ∧ ¬ Settled (ban r) (freeToLeave d) :=
  unsettled_of_outranks (fun h => Rank.noConfusion h) (fun h => h) hd
    (not_moreSpecific_of (t := ⟨.travelSheet, true, false, false, false, true⟩) ⟨rfl, rfl⟩ (fun h => h.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)))
    (fun h => h) (fun h => h)

/-- Every request of this kind collides unless the refusal is necessary: the only way out, nothing else against it, a debt, no removal. -/
theorem collide_of (d : Nat) (s : Request) (ho : s.onlyWayOut = true) (he : s.otherwiseEntitled = true) (hu : s.unpaid = true)
    (hr : s.removal = false) (hn : ¬ necessary.Holds s) : Collide (ban .banCoversAll) (freeToLeave d) s := by
  refine ⟨⟨Or.inl hu, ?_⟩, ⟨⟨ho, he⟩, ?_⟩, fun c h => Decision.noConfusion (h.1.symm.trans h.2)⟩
  · intro e h
    simp only [ban, List.mem_cons, List.not_mem_nil, or_false] at h
    rcases h with rfl | rfl
    · exact fun h => Bool.noConfusion (hr.symm.trans h.1)
    · exact fun h => Reading.noConfusion h.1
  · intro e h
    cases List.mem_singleton.1 h
    exact hn

/-- The witness in words: a person whose citizenship of BiH has ended lives lawfully in Tuzla and has no passport. They ask for a travel sheet to visit a sick parent for a week. A fine of 300 KM is unpaid because they have no means; they
have a home and family here and nobody suspects that they will stay away. Čl. 43 st. 1 tač. c gives them the sheet, čl. 44 st. 1 tač. b orders the Service to refuse it until the fine is paid. If the refusal is not necessary in a democratic
society in this case, čl. 2 of Protocol 4 orders the Service to issue it. -/
theorem conflict (d : Nat) (hd : d ≤ 20151125) (hn : ¬ necessary.Holds witness) : GenuineConflict (ban .banCoversAll) (freeToLeave d) :=
  ⟨witness, collide_of d witness rfl rfl rfl rfl hn, (unsettled _ d hd).2, (unsettled _ d hd).1⟩

/-- The same for a stateless person, where čl. 42 st. 1 does not displace čl. 44. -/
theorem conflict_stateless (d : Nat) (hd : d ≤ 20151125) (hn : ¬ necessary.Holds witnessStateless) : GenuineConflict (ban .banCoversAll) (freeToLeave d) :=
  ⟨witnessStateless, collide_of d witnessStateless rfl rfl rfl rfl hn, (unsettled _ d hd).2, (unsettled _ d hd).1⟩

/-- Protocol 4 is the higher norm (Constitution čl. II st. 2). That says which norm to apply and does not cure the ban. -/
theorem protocol_superior (r : Reading) (d : Nat) : PrevailsBy .superior (freeToLeave d) (ban r) :=
  ⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩

/-! ## Controls -/

/-- If the refusal is necessary in a democratic society in the case, nothing collides. -/
theorem no_collision_if_necessary (r : Reading) (d : Nat) (s : Request) (h : necessary.Holds s) : ¬ Collide (ban r) (freeToLeave d) s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- If the conventions displace čl. 44, stateless persons are outside the ban; the first witness is not affected. -/
theorem no_collision_if_conventions_displace (d : Nat) (s : Request) (h : s.document = .statelessDocument) : ¬ Collide (ban .conventionsDisplace) (freeToLeave d) s :=
  not_collide_of_defeated_left ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self _ _), rfl, h⟩

/-- A travel sheet for a person being removed is outside the ban (čl. 44 st. 4). -/
theorem no_collision_if_removal (r : Reading) (d : Nat) (s : Request) (h : s.removal = true) (hs : s.document = .travelSheet) : ¬ Collide (ban r) (freeToLeave d) s :=
  not_collide_of_defeated_left ⟨_, List.mem_cons_self _ _, h, hs⟩

/-- A person with another document can leave without this one. -/
theorem no_collision_if_other_document (r : Reading) (d : Nat) (s : Request) (h : s.onlyWayOut = false) : ¬ Collide (ban r) (freeToLeave d) s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.1)

/-- The reading not taken: refusing a document restricts nothing, so čl. 2 leaves the decision on it free. -/
def refusalNoRestriction (d : Nat) : Norm Request Decision :=
  { freeToLeave d with deontic := .duty fun _ _ => True }

theorem no_collision_if_refusal_no_restriction (r : Reading) (d : Nat) (s : Request) : ¬ Collide (ban r) (refusalNoRestriction d) s :=
  fun hc => hc.2.2 .refuse ⟨rfl, trivial⟩

end BihLaw.Findings.Bih3372
