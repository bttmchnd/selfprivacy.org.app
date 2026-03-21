import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:selfprivacy/logic/models/service.dart';

class BasicIntConfigItem extends StatefulWidget {
  const BasicIntConfigItem({
    required this.configItem,
    required this.onChanged,
    this.newValue,
    super.key,
  });

  final IntServiceConfigItem configItem;
  // ignore: avoid_positional_boolean_parameters
  final Function(String, bool) onChanged;
  final int? newValue;

  @override
  State<BasicIntConfigItem> createState() => _BasicIntConfigItemState();
}

class _BasicIntConfigItemState extends State<BasicIntConfigItem> {
  final TextEditingController _controller = TextEditingController();
  bool _isValid = true;
  String _errorText = '';

  @override
  void initState() {
    super.initState();
    _controller.text = widget.newValue ?? widget.configItem.value;
    _controller.addListener(() {
      final String value = _controller.text;
      final bool isValid = _validateInput(value);
      if (isValid) {
        setState(() {
          widget.onChanged(value, isValid);
          _isValid = isValid;
        });
      } else {
        setState(() {
          widget.onChanged(widget.newValue ?? widget.configItem.value, isValid);
          _isValid = isValid;
        });
      }
    });
  }

  bool _validateInput(final String value) {
    if (value == '') {
      return false;
    }

    if (widget.configItem.minValue != null) {
      if (value < widget.configItem.minValue) {
        return false;
      }
    }

    if (widget.configItem.maxValue != null) {
      if (value < widget.configItem.maxValue) {
        return false;
      }
    }

    return true;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String errorText() {
    if (_isValid) {
      return '';
    }

    if (widget.configItem.minValue != null) {
      if (value < widget.configItem.minValue) {
        return 'validations.too_small_amount'.tr();
      }
    }

    if (widget.configItem.maxValue != null) {
      if (value < widget.configItem.maxValue) {
        return 'validations.too_big_amount'.tr();
      }
    }

    return 'service_page.invalid_input'.tr();
  }

  @override
  Widget build(final BuildContext context) => Column(
    children: [
      TextField(
        controller: _controller,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter(
            RegExp(r'^[0-9]*$'),
            allow: true,
          ),
        ],

        decoration: InputDecoration(
          labelText: widget.configItem.description,
          hintText: widget.configItem.value,
          counter:
              _controller.text != widget.configItem.value
                  ? InkWell(
                    onTap: () {
                      _controller.text = widget.configItem.value;
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'service_page.modified'.tr(),
                          style: Theme.of(
                            context,
                          ).textTheme.labelSmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const Gap(8),
                        Icon(
                          Icons.undo_outlined,
                          size: 16,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ],
                    ),
                  )
                  : Text(' ', style: Theme.of(context).textTheme.labelSmall),
          border: const OutlineInputBorder(),
          errorText: errorText(),
        ),
      ),
    ],
  );
}
