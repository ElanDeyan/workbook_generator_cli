import 'package:args/command_runner.dart';
import 'package:workbook_generator_cli/commands/generate_runner.dart';
import 'package:workbook_generator_cli/commands/messages_runner.dart';
import 'package:workbook_generator_cli/commands/new_runner.dart';

final class MainCommandRunner() extends CommandRunner<void> {
  this
    : super(
        'jwb',
        "A CLI for generating Jehovah's Witnesses' "
            'meeting workbook from a .yaml source file.',
      ) {
    addCommand(NewCommand());
    addCommand(GenerateCommand());
    addCommand(MessagesCommand());
  }
}
