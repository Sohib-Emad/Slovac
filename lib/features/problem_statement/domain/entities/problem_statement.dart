// Content models for the problem-statement screen and its four-step visual explanation.
//
// The file only defines the shape of the data: the problem statement, its limits and tags, the four
// explanation steps, each step split into consecutive frames that the user moves
// between or plays automatically, the graph state in each frame
// (settled nodes, distances, and highlighted edges), then the reference code
// and the common mistakes. The file knows neither the data source nor how it is displayed.

import 'package:equatable/equatable.dart';

/// A single graphic scene inside an explanation frame, drawing the problem itself, not generic decoration.
///
/// The [kind] determines the scene's shape (a DP array, nodes and edges, a grid of cells,
/// time intervals, a tree, letters, two heaps...), and [data] holds the scene state at
/// this moment as it came from the database: the values, the cursor, and the chosen
/// or visited elements, so the drawing actually changes from one frame to the next.
class VisualScene extends Equatable {
  /// Creates a scene with its kind and its state data.
  const VisualScene({required this.kind, required this.data});

  /// The scene kind, such as dp_array, graph, or grid.
  final String kind;

  /// The scene state in this frame as JSON, as stored in the database.
  final Map<String, dynamic> data;

  /// The fields on which equality of two scenes is based.
  @override
  List<Object?> get props => [kind, data.toString()];
}

/// A single frame inside an explanation step: text explaining the moment and its accompanying scene state.
class ExplanationFrame extends Equatable {
  /// Creates a frame with its text and scene; empty lists mean "nothing highlighted".
  const ExplanationFrame({
    required this.heading,
    required this.body,
    this.scene,
    this.settled = const [],
    this.distances = const [],
    this.highlightedEdges = const [],
    this.showFinalPath = false,
  });

  /// The graphic scene simulating the problem in this frame, or null for old data
  /// with no scene (in which case no generic substitute graphics are shown).
  final VisualScene? scene;

  /// The frame title inside the explanation panel, such as "1 — What the statement means".
  final String heading;

  /// The explanation text the user reads in this frame.
  final String body;

  /// The numbers of the nodes Dijkstra's algorithm has settled by this frame,
  /// drawn in black in the graph.
  final List<int> settled;

  /// The best known distance for each node, indexed by the node number itself:
  /// element zero is unused, and -1 means the distance is not known yet (INF).
  /// An empty list means no distances are shown in this frame at all.
  final List<int> distances;

  /// The highlighted edges in this frame in "from-to" form, such as "1-2",
  /// drawn thicker and in green to distinguish them from the rest of the graph's edges.
  final List<String> highlightedEdges;

  /// Whether the final shortest path is drawn fully in green in this frame.
  final bool showFinalPath;

  /// The fields on which equality of two frames is based.
  @override
  List<Object?> get props => [
        heading,
        body,
        scene,
        settled,
        distances,
        highlightedEdges,
        showFinalPath,
      ];
}

/// One explanation step of the four, holding its consecutive frames.
class ExplanationStep extends Equatable {
  /// Creates a step with its title and frames; it must hold at least one frame.
  const ExplanationStep({required this.title, required this.frames});

  /// The step title as shown on its card, such as "What the statement means".
  final String title;

  /// The step's frames in the order they are shown during playback or navigation.
  final List<ExplanationFrame> frames;

  /// The fields on which equality of two steps is based.
  @override
  List<Object?> get props => [title, frames];
}

/// One common mistake and its usual outcome when it happens (WA or TLE).
class CommonMistake extends Equatable {
  /// Creates a common mistake with its text and outcome.
  const CommonMistake({required this.text, required this.result});

  /// The mistake description as shown in the "Mistakes most people make" table.
  final String text;

  /// The mistake's short outcome, such as WA for a wrong answer or TLE for the time limit.
  final String result;

  /// The fields on which equality of two mistakes is based.
  @override
  List<Object?> get props => [text, result];
}

/// The full problem-statement screen content: statement, limits, explanation, code, and mistakes.
class ProblemStatement extends Equatable {
  /// Creates the problem content with all its fields; all are required so no screen is incomplete.
  const ProblemStatement({
    required this.title,
    required this.description,
    required this.codeLabel,
    required this.rating,
    required this.timeLimit,
    required this.memoryLimit,
    required this.tags,
    required this.inputSpec,
    required this.steps,
    required this.referenceCode,
    required this.mistakes,
    required this.quickRule,
    this.outputSpec = '',
    this.sampleInput = '',
    this.sampleOutput = '',
    this.sampleExplanation = '',
    this.constraints = '',
    this.hints = const [],
    this.starterCpp = '',
    this.starterPython = '',
    this.starterJava = '',
    this.solutionCpp = '',
    this.solutionPython = '',
    this.solutionJava = '',
  });

  /// The problem name, which is the screen's large title.
  final String title;

  /// A short description of the problem shown directly under the title.
  final String description;

  /// The problem's code at its source, such as CF 20C, shown in the data card.
  final String codeLabel;

  /// The problem's numeric difficulty on the rating scale, such as 1500.
  final int rating;

  /// The time limit in ready-to-display form, such as 2s.
  final String timeLimit;

  /// The memory limit in ready-to-display form, such as 256MB.
  final String memoryLimit;

  /// Topic tags in English, such as Graphs and Dijkstra.
  final List<String> tags;

  /// The format of the problem's input as it actually arrives in the input.
  final String inputSpec;

  /// The four visual-explanation steps in display order.
  final List<ExplanationStep> steps;

  /// The full reference solution code in C++, shown as is in a black card.
  final String referenceCode;

  /// The common mistakes and their outcomes for the table at the bottom of the screen.
  final List<CommonMistake> mistakes;

  /// A closing quick rule linking the weight type to the suitable algorithm.
  final String quickRule;

  /// The format of the output to print, from the problem's own data.
  final String outputSpec;

  /// The numeric example's input as it is actually written in the input.
  final String sampleInput;

  /// The example's expected output as it is actually printed.
  final String sampleOutput;

  /// An Arabic explanation of why the example's output is exactly this output.
  final String sampleExplanation;

  /// The problem's constraints on the input size and values.
  final String constraints;

  /// Four graduated hints specific to this problem, the fourth being a summary of the solution.
  final List<String> hints;

  /// The problem's C++ starter template: it reads its input and sets up its structure.
  final String starterCpp;

  /// The problem's Python starter template with the same idea.
  final String starterPython;

  /// The full C++ solution, loaded into the editor when the fourth hint is revealed.
  final String solutionCpp;

  /// The full Python solution for the same purpose.
  final String solutionPython;

  /// The problem's Java starter template with the same idea.
  final String starterJava;

  /// The full Java solution for the same purpose.
  final String solutionJava;

  /// The fields on which equality of two contents is based.
  @override
  List<Object?> get props => [
        title,
        description,
        codeLabel,
        rating,
        timeLimit,
        memoryLimit,
        tags,
        inputSpec,
        steps,
        referenceCode,
        mistakes,
        quickRule,
        outputSpec,
        sampleInput,
        sampleOutput,
        sampleExplanation,
        constraints,
        hints,
        starterCpp,
        starterPython,
        starterJava,
        solutionCpp,
        solutionPython,
        solutionJava,
      ];
}
