#import "../template.typ" : template
#import "../title.typ": title-page

#title-page(
	course: "Машинное обучение и большие данные",
	number: 3,
	teacher-name: "Раскопина А.С.",
	teacher-position: "ассистент",
	title: "Рекуррентные нейронные сети"
)

#show: template

#outline()

#set heading(numbering: none)
= Цель работы
Изучить принципы работы рекуррентных нейронных сетей для
прогнозирования временных рядов.

*Задачи*:
1. Ознакомиться с рекуррентными нейросетями
2. Подготовить датасет, включая предобработку
3. Обучить RNN, LSTM, GRU
4. Оценить точность модели с помощью метрик MSE, MAE и $R^2$.
5. Составить отчет с анализом результатов и выводами.
*Вариант 11*

*Датасет*:

#link("https://www.kaggle.com/datasets/subhamjain/temperature-of-all-countries-19952020/data")[#underline([Temperature of All Countries])]
(город: Moscow)

= Ход работы

Первым делом был загружен датасет (@dataset_download[рис.])

#figure(
	image("screenshots/dataset_download.png"),
	caption: [Загрузка датасета]
) <dataset_download>

Датасет был преобразован. Оставлены только дата и средняяя температура 
(@merge_dataset[рис.]).

#figure(
	image("screenshots/merge_dataset.png"),
	caption: [Преобразование датасета]
) <merge_dataset>

К данным был применён шум (@noise[рис.]).

#figure(
	image("screenshots/noise.png"),
	caption: [Применение шума]
) <noise>

Выполнена нормализация данных (@scaler[рис.]).

#figure(
	image("screenshots/scaler.png"),
	caption: [Нормализация данных]
) <scaler>

Выделены последрвательности и произведено разделение на тренироовочную 
и тестовую выборки (@split[рис.]).

#figure(
	image("screenshots/split.png"),
	caption: [Разделение данных]
) <split>

Была созданы модели RNN, LSTM и GRU.

*Листинг. Модель RNN*
```py
modelRNN = models.Sequential([
	layers.Input((sequence_length, 1)),
	layers.SimpleRNN(50, return_sequences=True),
	layers.Dropout(0.2),
	layers.SimpleRNN(50, return_sequences=False),
	layers.Dropout(0.2),
	layers.Dense(1)
])
```

*Листинг. Модель LSTM*
```py
modelLSTM = models.Sequential([
	layers.Input((sequence_length, 1)),
	layers.LSTM(50, return_sequences=True),
	layers.Dropout(0.2),
	layers.LSTM(50, return_sequences=False),
	layers.Dropout(0.2),
	layers.Dense(1)
])
```

*Листинг. Модель GRU*
```py
modelGRU = models.Sequential([
	layers.Input((sequence_length, 1)),
	layers.GRU(50, return_sequences=True),
	layers.Dropout(0.2),
	layers.GRU(50, return_sequences=False),
	layers.Dropout(0.2),
	layers.Dense(1)
])
```

Были обучены созданные модели и рассчитаны метрики (@metrics[рис.]).

#figure(
	image("screenshots/metrics.png"),
	caption: [Метрики моделей],
) <metrics>

Лучший результат --- у GRU, худший --- у простой RNN.

Далее представлены графики, демонстрирующие снижение `loss` в процессе 
обучения (@rnn[рис.]-@gru[]).

#figure(
	image("screenshots/rnn.png"),
	caption: [График RNN],
) <rnn>

#figure(
	image("screenshots/lstm.png"),
	caption: [График LSTM],
) <lstm>

#figure(
	image("screenshots/gru.png"),
	caption: [График GRU],
) <gru>

= Вывод

В ходе выполнения лабораторной работы были изучены принципы работы 
рекуррентных нейронных сетей для прогнозирования временных рядов.

Выполнено обучение трёх моделей: RNN, LSTM, GRU. Произведено сравнение
по метрикам: MSE, MAE, $R^2$.

Лучший результат по всем показателям был выявлен у модели GRU, худший 
--- у RNN.