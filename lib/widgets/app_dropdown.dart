import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:flutter/material.dart';

class ButtonWidget extends StatelessWidget {
  const ButtonWidget({super.key, this.height, this.width, this.onTap, this.isError = false, this.child});
  final bool isError;
  final double? height;
  final double? width;

  final VoidCallback? onTap;

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width,
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: isError ? AppColors.red : AppColors.green),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
            child: Center(child: child ?? const SizedBox()),
          ),
        ),
      ),
    );
  }
}

class MenuWidget<T> extends StatefulWidget {
  final Function(int) onChanged;
  final List<T> options;
  final bool isError;
  const MenuWidget({
    super.key,
    this.width,
    this.isError = false,
    required this.options,
    required this.onChanged,
    this.selectedItems,
  });

  final double? width;
  final List<int>? selectedItems;
  @override
  State<MenuWidget<T>> createState() => _MenuWidgetState<T>();
}

class _MenuWidgetState<T> extends State<MenuWidget<T>> {
  List<int> selectedItems = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        selectedItems = [...?widget.selectedItems];
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width ?? 200,
      padding: const EdgeInsets.all(12),
      // margin: const EdgeInsets.only(top: 10),
      decoration: ShapeDecoration(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.green),
        ),
        shadows: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.20),
            blurRadius: 32,
            offset: const Offset(0, 20),
            spreadRadius: -8,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...List.generate(
            widget.options.length,
            (index) => Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () {
                      if (selectedItems.contains(index)) {
                        selectedItems.remove(index);
                      } else {
                        selectedItems.add(index);
                      }
                      setState(() {});
                      widget.onChanged(index);
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              widget.options[index].toString()[0].toUpperCase() +
                                  widget.options[index].toString().substring(1),
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.green),
                            ),
                            if (selectedItems.contains(index)) Icon(Icons.check_circle, color: Colors.green),
                          ],
                        ),
                        if (index != widget.options.length - 1) ...[
                          SizedBox(height: 6),
                          Divider(color: AppColors.green, height: 14),
                        ],
                      ],
                    ),
                  ),
                  if (index != widget.options.length - 1) SizedBox(height: 6),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AppDropdown<T> extends StatefulWidget {
  final ValueChanged<T> onChanged;
  final List<T> options;
  final int? initialSelection;
  final String? initialMessage;
  final bool noValidation;

  const AppDropdown({
    super.key,
    required this.onChanged,
    required this.options,
    this.initialMessage,
    this.initialSelection,
    this.noValidation = false,
  });

  @override
  State<StatefulWidget> createState() => AppDropdownState<T>();
}

class AppDropdownState<T> extends State<AppDropdown<T>> {
  final OverlayPortalController _tooltipController = OverlayPortalController();
  final _link = LayerLink();
  double? _buttonWidth;
  int? selectedOption;

  @override
  void initState() {
    super.initState();
    selectedOption = widget.initialSelection;
  }

  void resetDropdown() {
    setState(() {
      selectedOption = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: OverlayPortal(
        controller: _tooltipController,
        overlayChildBuilder: (BuildContext context) {
          return Stack(
            children: [
              // Listener to detect clicks outside the dropdown
              Listener(
                onPointerDown: (_) {
                  _tooltipController.hide();
                },
                child: Container(
                  color: Colors.transparent,
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height,
                ),
              ),
              // Dropdown menu
              CompositedTransformFollower(
                link: _link,
                targetAnchor: Alignment.bottomLeft,
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: MenuWidget(
                    onChanged: (val) {
                      setState(() {
                        selectedOption = val;
                      });
                      widget.onChanged(widget.options[val]);
                      _tooltipController.hide();
                    },
                    width: _buttonWidth,
                    options: widget.options,
                  ),
                ),
              ),
            ],
          );
        },
        child: FormField<String>(
          initialValue: selectedOption != null ? widget.options[selectedOption!].toString() : null,
          // validator: widget.noValidation
          //     ? null
          //     : (value) => selectedOption == null
          //         ? AppStrings.requiredField
          //         : validateDropdown(widget.options[selectedOption!]),
          builder: (FormFieldState<String> field) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ButtonWidget(
                isError: field.hasError,
                onTap: onTap,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        selectedOption != null
                            ? widget.options.isNotEmpty
                                  ? widget.options[selectedOption!]!.toString()[0].toUpperCase() +
                                        widget.options[selectedOption!].toString().substring(1)
                                  : widget.initialMessage ?? ''
                            : (widget.initialSelection != null && widget.options.isNotEmpty
                                  ? widget.options.first.toString()
                                  : widget.initialMessage ?? ''),
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.green),
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.keyboard_arrow_down),
                  ],
                ),
              ),
              SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }

  void onTap() {
    _buttonWidth = context.size?.width;
    _tooltipController.toggle();
  }
}

class MultipleSelectDropDown<T> extends StatefulWidget {
  final ValueChanged<List<T>> onChanged;
  final List<T> options;
  final List<int>? initialSelection;
  final String? initialMessage;
  final bool noValidation;

  const MultipleSelectDropDown({
    super.key,
    required this.onChanged,
    required this.options,
    this.initialMessage,
    this.initialSelection,
    this.noValidation = false,
  });

  @override
  State<StatefulWidget> createState() => MultipleSelectDropDownState<T>();
}

class MultipleSelectDropDownState<T> extends State<MultipleSelectDropDown<T>> {
  final OverlayPortalController _tooltipController = OverlayPortalController();
  final _link = LayerLink();
  double? _buttonWidth;
  List<int> selectedOption = [];
  @override
  void initState() {
    super.initState();
    selectedOption = widget.initialSelection ?? [];
  }

  void resetDropdown() {
    setState(() {
      selectedOption = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: OverlayPortal(
        controller: _tooltipController,
        overlayChildBuilder: (BuildContext context) {
          return Stack(
            children: [
              // Listener to detect clicks outside the dropdown
              Listener(
                onPointerDown: (_) {
                  _tooltipController.hide();
                },
                child: Container(
                  color: Colors.transparent,
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height,
                ),
              ),
              // Dropdown menu
              CompositedTransformFollower(
                link: _link,
                targetAnchor: Alignment.bottomLeft,
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: MenuWidget(
                    onChanged: (val) {
                      setState(() {
                        if (selectedOption.contains(val) == true) {
                          selectedOption.remove(val);
                        } else {
                          selectedOption.add(val);
                        }
                      });
                      widget.onChanged(
                        List.generate(selectedOption.length, (index) {
                          return widget.options[selectedOption[index]];
                        }),
                      );
                      // _tooltipController.hide();
                    },
                    width: _buttonWidth,
                    options: widget.options,
                    selectedItems: selectedOption,
                  ),
                ),
              ),
            ],
          );
        },
        child: FormField<String>(
          initialValue: selectedOption.isNotEmpty == true ? widget.options[0].toString() : null,
          // validator: widget.noValidation
          //     ? null
          //     : (value) => selectedOption == null
          //         ? AppStrings.requiredField
          //         : validateDropdown(widget.options[selectedOption!]),
          builder: (FormFieldState<String> field) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ButtonWidget(
                isError: field.hasError,
                onTap: onTap,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        widget.initialMessage ?? '',
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.green),
                      ),
                    ),
                    SizedBox(width: 4),
                  ],
                ),
              ),
              SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }

  void onTap() {
    _buttonWidth = context.size?.width;
    _tooltipController.toggle();
  }
}
