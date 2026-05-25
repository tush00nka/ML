#import "../template.typ" : template
#import "../title.typ": title-page

#title-page(
	course: "Машинное обучение и большие данные",
	number: 2,
	teacher-name: "Раскопина А.С.",
	teacher-position: "ассистент",
	title: "Классификация изображений с использованием сверточных нейронных сетей"
)

#show: template

#outline()

#set heading(numbering: none)
= Цель работы
Изучить принципы работы сверточные нейронных сетей для классификации
изображений, реализовать модель на основе transfer learning и провести
эксперименты на данных.

*Задачи*:
1. Ознакомиться с сверточными нейросетями, с концепцией transfer
	learning и предобученными сверточными нейронными сетями.
2. Подготовить датасет, включая предобработку
3. Обучить сверточную нейронную сеть
4. Исследовать предложенные три архитектуры предобученных сетей,
	сравнить их результаты с вашей сверточной нейросетью.
5. Адаптировать предобученные модели под задачу классификации
6. Провести обучение с замороженными и размороженными слоями.
7. Оценить качество моделей, вычислив метрики: Точность (Accuracy),
	Полноту (Recall), F1-score, Матрицу ошибок (Confusion Matrix)
8. Сравнить четыре модели между собой и определить лучшую для
	выбранной задачи.
9. Составить отчет с анализом результатов и выводами.

*Вариант 11*

*Датасет*:

#link("https://www.kaggle.com/datasets/hadiepratamatulili/anime-vs-cartoon-vs-human")[#underline([Anime VS Cartoon VS Human])]
(на картинке аниме, мультик
или человек)

*Сравнить свёрточные нейронные сети*:

CNN (обычная, обученная с нуля),
ResNet18, MobileNetV3, DenseNet121

= Ход работы

Первым делом был загружен датасет (@dataset_download[рис.])

#figure(
	image("screenshots/dataset_download.png"),
	caption: [Загрузка датасета]
) <dataset_download>

Далее датасет был разделён на тренировочную и валидационную выборки
(@split[рис.]).

#set image(height: 60%)
#figure(
	image("screenshots/split.png"),
	caption: [Разделение датасета]
) <split>
#set image(height: auto)

Была создана собственная CNN модель.

*Листинг. Собственная модель*
```py
def create_custom(input_shape=(12,128,3), num_classes=3):
	model = models.Sequential([
		layers.Rescaling(1./255, input_shape =(128,128,3)),
		
		layers.RandomFlip('horizontal'),
		layers.RandomRotation(0.1),
		layers.RandomZoom(0.1),
		layers.RandomBrightness(0.1),
		layers.RandomContrast(0.1),  

		layers.Conv2D(32,(3,3), padding='same', activation='relu'),
		layers.BatchNormalization(),
		layers.MaxPooling2D(2),

		layers.Conv2D(64,(3,3),padding = 'same', activation = 'relu'),
		layers.BatchNormalization(),
		layers.MaxPooling2D(2),

		layers.Conv2D(128, (3, 3), padding='same', activation='relu'),
		layers.BatchNormalization(),
		layers.GlobalAveragePooling2D(),

		layers.Dense(128, activation= 'relu'),
		layers.Dropout(0.5),
		layers.Dense(3, activation='softmax'),    
	])

	return model
```

\
\

Метрики после обучения модели представлены на @custom_report[рисунке].

#figure(
	image("screenshots/custom_report.png"),
	caption: [Метрики модели]
) <custom_report>

`Accuracy`, `F1-Score` и `Loss` отображены на графиках (@custom[рис.]).

#figure(
	image("screenshots/custom.png"),
	caption: [Метрики на графиках]
) <custom>

Матрица ошибок представлена на @custom_confusion[рисунке].

#figure(
	image("screenshots/custom_confusion.png"),
	caption: [Матрица ошибок]
) <custom_confusion>

Далее была загружена заранее натренированная модель ResNet18.
Модель была адаптирована под требуемый датасет. 

*Листинг. ResNet18*
```py
def create_resnet18(input_shape=(128, 128, 3), num_classes=3):
    backbone = keras_hub.models.ResNetBackbone.from_preset(
        "resnet_18_imagenet", input_shape=input_shape
    )
    
    backbone.trainable = False
    
    inputs = layers.Input(shape=input_shape)
    x = layers.Rescaling(1./255)(inputs)
    
    x = layers.RandomFlip('horizontal')(x)
    x = layers.RandomRotation(0.1)(x)
    x = layers.RandomZoom(0.1)(x)
    
    x = backbone(x)
    x = layers.GlobalAveragePooling2D()(x)
    
    x = layers.Dropout(0.5)(x)
    x = layers.Dense(256, activation='relu')(x)
    x = layers.BatchNormalization()(x)
    x = layers.Dropout(0.3)(x)
    x = layers.Dense(128, activation='relu')(x)
    x = layers.BatchNormalization()(x)
    x = layers.Dropout(0.3)(x)
    outputs = layers.Dense(num_classes, activation='softmax', dtype='float32')(x)
    
    model = keras.Model(inputs=inputs, outputs=outputs)
    return model
```

Метрики после обучения модели представлены на @resnet18_report[рисунке].

#figure(
	image("screenshots/resnet18_report.png"),
	caption: [Метрики модели]
) <resnet18_report>

`Accuracy`, `F1-Score` и `Loss` отображены на графиках (@resnet18[рис.]).

#figure(
	image("screenshots/resnet18.png"),
	caption: [Метрики на графиках]
) <resnet18>

Матрица ошибок представлена на @resnet18_confusion[рисунке].

#figure(
	image("screenshots/resnet18_confusion.png"),
	caption: [Матрица ошибок]
) <resnet18_confusion>

*Листинг. MobileNetV3*
```py
def create_mobilenetv3(input_shape=(128, 128, 3), num_classes=3):
    base_model = applications.MobileNetV3Large(
        weights='imagenet',
        include_top=False,
        input_shape=input_shape
    )
    
    base_model.trainable = False
    
    model = models.Sequential([
        layers.Rescaling(1./255, input_shape=input_shape),
        layers.RandomFlip('horizontal'),
        layers.RandomRotation(0.1),
        base_model,
        layers.GlobalAveragePooling2D(),
        layers.Dropout(0.5),
        layers.Dense(128, activation='relu'),
        layers.BatchNormalization(),
        layers.Dropout(0.3),
        layers.Dense(num_classes, activation='softmax', dtype='float32')
    ])
    
    return model
```

Метрики после обучения модели представлены на @mobilenetv3_report[рисунке].

#figure(
	image("screenshots/mobilenetv3_report.png"),
	caption: [Метрики модели]
) <mobilenetv3_report>

`Accuracy`, `F1-Score` и `Loss` отображены на графиках (@mobilenetv3[рис.]).

#figure(
	image("screenshots/mobilenetv3.png"),
	caption: [Метрики на графиках]
) <mobilenetv3>

Матрица ошибок представлена на @mobilenetv3_confusion[рисунке].

#figure(
	image("screenshots/mobilenetv3_confusion.png"),
	caption: [Матрица ошибок]
) <mobilenetv3_confusion>


*Листинг. DenseNet121*
```py
def create_densenet121(input_shape=(128, 128, 3), num_classes=3):
    base_model = applications.DenseNet121(
        weights='imagenet',
        include_top=False,
        input_shape=input_shape
    )
    
    base_model.trainable = False
    
    model = models.Sequential([
        layers.Rescaling(1./255, input_shape=input_shape),
        layers.RandomFlip('horizontal'),
        layers.RandomRotation(0.1),
        base_model,
        layers.GlobalAveragePooling2D(),
        layers.Dropout(0.5),
        layers.Dense(256, activation='relu'),
        layers.BatchNormalization(),
        layers.Dropout(0.3),
        layers.Dense(num_classes, activation='softmax', dtype='float32')
    ])
    
    return model
```

Метрики после обучения модели представлены на @densenet121_report[рисунке].

#figure(
	image("screenshots/densenet121_report.png"),
	caption: [Метрики модели]
) <densenet121_report>

`Accuracy`, `F1-Score` и `Loss` отображены на графиках (@densenet121[рис.]).

#figure(
	image("screenshots/densenet121.png"),
	caption: [Метрики на графиках]
) <densenet121>

Матрица ошибок представлена на @densenet121_confusion[рисунке].

#figure(
	image("screenshots/densenet121_confusion.png"),
	caption: [Матрица ошибок]
) <densenet121_confusion>

Для модели MobileNetV3 имеет смысл применить дообучение, так как она 
справляется хуже двух других предобученных.

Метрики после дообучения модели представлены на @tuned_report[рисунке].

#figure(
	image("screenshots/tuned_report.png"),
	caption: [Метрики модели]
) <tuned_report>

`Accuracy`, `F1-Score` и `Loss` отображены на графиках (@tuned[рис.]).

#figure(
	image("screenshots/tuned.png"),
	caption: [Метрики на графиках]
) <tuned>

Матрица ошибок представлена на @tuned_confusion[рисунке].

#figure(
	image("screenshots/tuned_confusion.png"),
	caption: [Матрица ошибок]
) <tuned_confusion>


= Вывод

В ходе выполнения лабораторной работы были изучены основы работы со 
свёрточными нейронными сетями (CNN) для классификации изображений, 
обучена модель на подготовленном датасете, произведены анализ и оценка 
полученных результатов. Произведено сравнение с тремя pre-trained моделями.

Лучшие результаты показали модели ResNet18 и DenseNet121 с метриками F1
близкими к единице. Чуть хуже справилась дообученная модель MobileNetV3 ---
F1 = 0.99. MobileNetV3 без дообучения показала результат ещё хуже --- 0.89.

Хуже всего справилась с задачей собственная модель --- всего 62% точности,
что однако в два раза лучше, чем случайное угадывание.

Таким образом для задачи классификации изображений лучше всего подходят
модели ResNet18 и DenseNet121. Они отлично справляются даже без дообучения.