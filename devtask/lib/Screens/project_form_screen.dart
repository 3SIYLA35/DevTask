




import 'package:devtask/Models/project.dart';
import 'package:devtask/Widgets/stat_card.dart';
import 'package:devtask/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../Widgets/project_card.dart';

class ProjectFormScreen extends StatefulWidget{
  final Project? project;
  final void Function(Project project)? onSave;
  const ProjectFormScreen({
    super.key,
    this.project,
    this.onSave
  });
  bool get isEditing => project!=null;
  @override
  State<StatefulWidget> createState()=> _ProjectFormScreenState();
}
class _ProjectFormScreenState extends State<ProjectFormScreen>{
  static const List<String> _availableTags=[
    "Mobile",
    "flutter",
    "produit",
    "qualiter"
  ];

  static const  List<String> _frenchmonth=[
    'janv',
    'fevr',
    'mars',
    'avr',
    'mai',
    'juin',
    'juil',
    'août',
    'sept',
    'oct',
    'nov',
    'déc',
  ];
  final GlobalKey<FormState> _formKey=GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late DateTime _selectedDate;
  late String _selectedTag;
  late ProjectStatus _selectedStatus;
  bool _hasNameError=false;
  @override
  void initState() {
    super.initState();
    final existing=widget.project;
    _nameController=TextEditingController(text: existing?.name??'');
    _descriptionController=TextEditingController(text: existing?.description??'');
    _selectedDate=existing?.dueDate??DateTime(2026,12,12);
    _selectedTag=existing?.tag??'mobile';
    if(!_availableTags.contains(_selectedTag)){
      _selectedTag=_availableTags.first;
    }
    _selectedStatus=existing?.status??ProjectStatus.active;;
  }
  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
  String _formatDateFr(DateTime date){
    final monthLabel=_frenchmonth[date.month-1];
    return '${date.day} $monthLabel ${date.year}';
  }
  Future<void> _pickDueDate()async{
    final picked=await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context,child){
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primaryPurple,
              primary: AppColors.primaryPurple,
              surface: AppColors.cardWhite,
              onSurface: AppColors.darkSurface
            )
          ),
          child: child!,
        );
      }
    );
    if(picked!=null){
      setState(() {
        _selectedDate=picked;
      });
    }
  }

  void _submitForm(){
    final isValid=_formKey.currentState?.validate()??false;
    setState(() {
      _hasNameError=!isValid;
    });
    if(!isValid)return;
    final name=_nameController.text.trim();
    final description=_descriptionController.text.trim();
    final resultProject=Project(
      id: widget.project?.id??'p_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      description: description,
      dueDate: _selectedDate,
      status: _selectedStatus,
      tag: _selectedTag
    );
    widget.onSave?.call(resultProject);

    final message=widget.isEditing
    ?"projet modifier avec succes"
    :"projet cree avec succes";
    ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius:BorderRadius.circular(AppRadius.md),

        ),
        content: Row(
          children: [
            const Icon(
              Icons.check_circle,
              color:AppColors.successGreen,
              size: 20,
            ),
            const SizedBox(width:AppSpacing.md,),
            Expanded(child: 
            Text(
              message,
              style: const TextStyle(
                color:Colors.white,
                fontSize: 14
              ),
            ))
          ],
        ),
      )
    );
    Navigator.of(context).pop(resultProject);
    
 
  }

@override
 Widget build(BuildContext context){
      final isEditing=widget.isEditing;
      return Scaffold(
        backgroundColor: AppColors.lightBackground,
        appBar: AppBar(
          backgroundColor: AppColors.lightBackground,
          foregroundColor: AppColors.darkSurface,
          elevation: 0,
          leadingWidth: 56,
          leading: Padding(
            padding: const EdgeInsets.only(left: AppSpacing.lg),
            child: InkWell(
              onTap: ()=>Navigator.of(context).maybePop(),
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.textMuted.withValues(alpha:0.2 )
                  )
                ),
                child: const Icon(
                  Icons.arrow_back,
                  size: 20,
                  color: AppColors.darkSurface,
                ),
              ),
            ),
          ),
          title: Text(
            isEditing?"modifier le projet":"nouveau projet",
            style: TextStyle(
              color:AppColors.darkSurface,
              fontSize:20,
              fontWeight:FontWeight.w700

            )
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.lg),
              child: Center(
                child: Text(
                  isEditing?"edition":"creation",
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            )
          ],
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: AppSpacing.screenPadding,
              children: [
                SectionCard(
                  child:Column(
                    children: [
                      RichText(
                        text: const TextSpan(
                          text: "DevTask",
                          style: TextStyle(
                            color: AppColors.darkSurface,
                            fontSize: 12,
                            fontWeight: FontWeight.w500
                          ),
                          children: [
                            TextSpan(
                              text: "*",
                              style: TextStyle(
                                color: AppColors.dangerRed,
                                fontWeight: FontWeight.w700
                              )
                            )
                          ]
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs,),
                      TextFormField(
                        controller: _nameController,
                        textInputAction:TextInputAction.next,
                        style: const TextStyle(
                          color: AppColors.darkSurface,
                          fontSize: 16,

                        ),
                        decoration: InputDecoration(
                          hintText: "api paiement",
                          hintStyle: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 16
                          ),
                          filled: true,
                          fillColor: AppColors.lightBackground,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.md
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AppRadius.md
                            ),
                            borderSide: BorderSide(
                              color:_hasNameError
                              ?AppColors.dangerRed
                              :AppColors.textMuted.withValues(alpha: 0.25),
                              width: _hasNameError?2:1,
                            )
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            borderSide: BorderSide(
                              color: _hasNameError
                              ?AppColors.dangerRed
                              :AppColors.primaryPurple,
                              width: 2
                            ),
                          
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            borderSide: const BorderSide(
                              color: AppColors.dangerRed,
                              width: 2
                            )
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            borderSide: const BorderSide(
                              color: AppColors.dangerRed,
                              width: 2,
                            )
                          ),
                          errorStyle: const TextStyle(
                            color: AppColors.dangerRed,
                            fontSize:12,
                            fontWeight: FontWeight.w500
                          )
                        ),
                        onChanged: (_)=>{
                          if(_hasNameError){
                            setState(() {
                              _hasNameError=false;
                            })
                          }
                        },
                        validator: (value){
                          if(value==null||value.trim().isEmpty){
                            return "le titre du projet esrt obligatoire";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.xs,),
                      const Text("obligatoire",
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12
                      ),)
                    ],
                  )
                  ),
                  const SizedBox(height: AppSpacing.md,),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Description",
                          style: TextStyle(
                            color: AppColors.darkSurface,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs,),
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 3,
                          textInputAction: TextInputAction.newline,
                          style: const TextStyle(
                            color: AppColors.darkSurface,
                            fontSize: 14
                          ),
                          decoration: InputDecoration(
                            hintText: "Objective du sprint",
                            hintStyle: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 14
                            ),
                            filled: true ,
                            fillColor: AppColors.lightBackground,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                              vertical: AppSpacing.md
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              borderSide: BorderSide(
                                color: AppColors.textMuted.withValues(alpha: 0.25)
                              )
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              borderSide: const BorderSide(
                                color: AppColors.primaryPurple,
                                width: 2
                              )
                            )
                          ),
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md,),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: const TextSpan(
                            text: "Date d'echeance",
                            style: TextStyle(
                              color: AppColors.darkSurface ,
                              fontSize: 12,
                              fontWeight: FontWeight.w500
                            ),
                            children: [
                              TextSpan(
                                text: "*",
                                style: TextStyle(
                                  color: AppColors.dangerRed,
                                  fontWeight: FontWeight.w700
                                )
                              )
                            ]
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs,),
                        InkWell(
                          onTap: _pickDueDate,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                              vertical: AppSpacing.md
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.lightBackground,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              border: Border.all(
                                color: AppColors.textMuted.withValues(alpha: 0.25),
                              )
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today,
                                      color: AppColors.primaryPurple,
                                    ),
                                    const SizedBox(width: AppSpacing.md,),
                                    Text(
                                      _formatDateFr(_selectedDate),
                                      style: const TextStyle(
                                        color: AppColors.darkSurface,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500
                                      ),
                                    )
                                  ],
                                ),
                                const Icon(
                                  Icons.expand_more,
                                  size: 20,
                                  color: AppColors.textMuted,
                                )
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs,),
                        const Text(
                          "selector ",
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12
                          ),
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md,),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "CAtegorie",
                          style: TextStyle(
                            color: AppColors.darkSurface,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm,),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children:_availableTags.map((tag){
                            final isSelected=_selectedTag==tag;
                            return InkWell(
                              onTap: (){
                                setState(() {
                                  _selectedTag=tag;
                                });
                              },
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.sm,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                  ?AppColors.primaryPurple
                                  :AppColors.lightBackground,
                                  borderRadius: BorderRadius.circular(AppRadius.sm),
                                  border: isSelected
                                  ?null
                                  :Border.all(
                                    color: AppColors.textMuted
                                    .withValues(alpha: 0.25),
                                  )
                                ),
                                child: Text(
                                  tag,
                                  style: TextStyle(
                                    color: isSelected
                                    ?Colors.white
                                    :AppColors.textMuted,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: AppSpacing.lg,),
                        const Text(
                          "status intial",
                          style: TextStyle(
                            color: AppColors.darkSurface,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm,),
                        Row(
                          children: [
                            Expanded(
                              child: StatusOptionChip(
                                label:"en cours",
                                icon:Icons.bolt,
                                isSelected:_selectedStatus==ProjectStatus.active,
                                activeBgColor:AppColors.warningAmber.withValues(alpha: 0.15),
                                activeBorderColor:AppColors.warningAmber.withValues(alpha: 0.45),
                                activeIconColor:AppColors.warningAmber,
                                onTap:(){
                                  setState(() {
                                    _selectedStatus=ProjectStatus.active;
                                  });
                                }
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm,),
                            Expanded(
                              child: StatusOptionChip(
                                label:"termine",
                                icon:Icons.check_circle,
                                isSelected:_selectedStatus==ProjectStatus.completed,
                                activeBgColor:AppColors.successGreen.withValues(alpha: 0.15),
                                activeBorderColor:AppColors.successGreen.withValues(alpha: 0.45),
                                activeIconColor:AppColors.successGreen,

                                onTap:(){
                                  setState(() {
                                    _selectedStatus=ProjectStatus.completed;
                                  });
                                }
                              ),
                            )
                          ],
                        )
                      ],
                    ),
                  )

              ],
            ),
          ),
        ),
        bottomNavigationBar: Container(
          color: AppColors.lightBackground,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: SafeArea(
            top: false,
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  )
                ),
                child: Text(
                  isEditing?"Enregistrer les omdifications ":"cree le projet",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
  
}

