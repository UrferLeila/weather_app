import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weather_app/src/constant/app_size.dart';

class StyledTitle extends StatelessWidget {
  const StyledTitle(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.roboto(
        textStyle: Theme.of(context).textTheme.titleLarge,
        color: color ?? Theme.of(context).colorScheme.onSurface,
      ),
      textAlign: TextAlign.center,
      softWrap: true,
    );
  }
}

class StyledTitleMedium extends StatelessWidget {
  const StyledTitleMedium(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: GoogleFonts.roboto(
          textStyle: Theme.of(context).textTheme.titleMedium,
          color: color ?? Theme.of(context).colorScheme.onSurface,
          fontSize: Sizes.p42,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class StyledTitleSmall extends StatelessWidget {
  const StyledTitleSmall(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.roboto(
        textStyle: Theme.of(context).textTheme.titleSmall,
        color: color ?? Theme.of(context).colorScheme.onSurface,
        fontSize: Sizes.p28,
        fontWeight: FontWeight.bold,
      ),
      textAlign: TextAlign.center,
      softWrap: true,
    );
  }
}

class StyledText extends StatelessWidget {
  const StyledText(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.roboto(
        textStyle: Theme.of(context).textTheme.bodyLarge,
        color: color ?? Theme.of(context).colorScheme.onSurface,
        fontWeight: FontWeight.bold,
        fontSize: Sizes.p24,
      ),
      textAlign: TextAlign.center,
      softWrap: true,
    );
  }
}

class StyledTextMedium extends StatelessWidget {
  const StyledTextMedium(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.roboto(
        textStyle: Theme.of(context).textTheme.bodyMedium,
        color: color ?? Theme.of(context).colorScheme.onSurface,
        fontSize: Sizes.p16,
      ),
      textAlign: TextAlign.center,
      softWrap: true,
    );
  }
}

class StyledTextSmall extends StatelessWidget {
  const StyledTextSmall(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.roboto(
        textStyle: Theme.of(context).textTheme.bodySmall,
        color: color ?? Theme.of(context).colorScheme.onSurface,
        fontSize: Sizes.p20,
      ),
      textAlign: TextAlign.center,
      softWrap: true,
    );
  }
}

class StyledTextGrey extends StatelessWidget {
  const StyledTextGrey(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.roboto(
        textStyle: Theme.of(context).textTheme.labelLarge,
        color: Colors.grey.shade700,
        fontSize: Sizes.p16,
        fontWeight: FontWeight.w500,
      ),
      textAlign: TextAlign.center,
      softWrap: true,
    );
  }
}

class StyledTextGreyMedium extends StatelessWidget {
  const StyledTextGreyMedium(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.roboto(
        textStyle: Theme.of(context).textTheme.labelMedium,
        color: Colors.grey,
        fontSize: Sizes.p12,
        fontStyle: FontStyle.italic,
      ),
      textAlign: TextAlign.center,
      softWrap: true,
    );
  }
}
