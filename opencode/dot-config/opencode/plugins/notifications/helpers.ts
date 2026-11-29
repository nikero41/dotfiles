import { Effect, Schema as S, Stream } from "effect";
import { ChildProcess, ChildProcessSpawner } from "effect/process";

class CommandFailed extends S.TaggedError<CommandFailed>()("CommandFailed", {
	command: S.String,
	exitCode: S.Number,
	stderr: S.String,
}) {}

export const exec = (command: string, ...args: string[]) =>
	Effect.gen(function* () {
		const spawner = yield* ChildProcessSpawner.ChildProcessSpawner;

		const child = yield* spawner.spawn(
			ChildProcess.make(command, args, {
				killSignal: "SIGKILL",
				stdin: "ignore",
				stdout: "pipe",
				stderr: "pipe",
			}),
		);

		const [stdout, stderr, exitCode] = yield* Effect.all(
			[
				child.stdout.pipe(Stream.decodeText(), Stream.mkString),
				child.stderr.pipe(Stream.decodeText(), Stream.mkString),
				child.exitCode,
			],
			{ concurrency: "unbounded" },
		);

		if (exitCode !== 0) {
			return yield* new CommandFailed({ command, exitCode, stderr });
		}

		return stdout;
	}).pipe(Effect.scoped, Effect.timeout("5 seconds"));

// Effect.callback<string, ExecException>(resume => {
// 	execFile(
// 		cmd,
// 		args,
// 		{ timeout: 5000, killSignal: "SIGKILL" },
// 		(error, stdout) =>
// 			resume(error ? Effect.fail(error) : Effect.succeed(stdout)),
// 	);
// }).pipe(Effect.uninterruptible);
