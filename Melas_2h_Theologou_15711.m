clear;
clc;

disp('2η Άσκηση Μελάς - Θεολόγου Άγγελος 15711')

%ελεγχος ΑΕΜ και διαβασμα αρχειου
AEM = 15711;
if mod(AEM,2) == 0
    data = xlsread('Weibull data.xlsx','station_2');%αρτιος
else
    data = xlsread('Weibull data.xlsx','station_1');%περιττος
end

%ορισμος μεταβλητων 
year = data(:,1);
month = data(:,2);
day = data(:,3);
time = data(:,4);

if mod(AEM,2) == 0
    speed_knot = data(:,5);
    direction = data(:,6);
else
    speed_knot = data(:,6);
    direction = data(:,5);
end

%Μετατροπή ταχύτητας σε m/s
speed = 0.51 * speed_knot;

%ευρεση πρωτου και τελευταίου έτους μετρήσεων
year_min = min(year); 
year_max = max(year);

year1 = randi([year_min,year_max-7],1);
year8 = year1 + 7;

%επιλογη δεδομένων αυτης της οκταετία 
oktaetia = find(year >= year1 & year <= year8);
v = speed(oktaetia);
direction8 = direction(oktaetia);

%θα υπολογίσουμε το F οπως στις διαφανειες

%1ο βήμα: χωριζουμε τις ταχυτητες σε διαστήματα ευρους 1m/s
edges = 0 : 1 : (max(v)+1);
%για τα διαστήματα 0-1, 1-2, 2-3 παίρνουμε ως τιμή του v το κέντρο τους
vcenters = edges(1:end-1) + 0.5;

%2ο βημα: συχνοτητα εμφανισης καθε διαστηματος
N = histcounts(v, edges);
Noliko = sum(N);% Συνολικός αριθμός μετρήσεων
freqsingle = N / Noliko;

%3ο βήμα: Πιθανότητα F(V <= V0) σε διαστηματα 0-1, 0-2κτλ προσθετoντας
%τις πιθανότητες
F = cumsum(freqsingle);

%ορισμός της Weibull
%ορισμός μεταβλητων X και Y
X = log(vcenters); 
Y = log(-log(1 - F));

% Εξαίρεση πιθανότητας F = 1 και F=0 για να μην υπαρχουν απροσδιοριστίες
valid_F = (F > 0) & (F < 1);
X = X(valid_F);
Y = Y(valid_F);

%γραμμικό fit και υπολογισμός k C απο ελαχίστων τετραγώνων
p = polyfit(X, Y, 1); 
k = p(1); 
C = exp(-p(2) / p(1)); 

% Εμφάνιση των αποτελεσμάτων
fprintf('Παράμετρος k = %.3f\n', k);
fprintf('Παράμετρος C = %.3f\n', C);

% Υπολογισμός f(V) Weibull
weibull = (k / C) * (vcenters / C).^(k-1) .* exp(-(vcenters / C).^k);

% Δημιουργία διαγράμματος 
figure;
bar(vcenters, freqsingle); 
hold on;
plot(vcenters, weibull, 'r-', 'LineWidth', 2); 
hold off; 
xlabel('Ταχύτητα ανέμου (m/s)');
ylabel('Πιθανότητα');
xlim([-0.5 31.5]);
title(sprintf('Διάγραμμα κατανομής ταχυτήτων και Καμπύλη Weibull\n για χρονική περίοδο %d - %d και συνολικό αριθμό μετρήσεων: %d\n ',year1,year8,Noliko));
legend('Παρατηριασιακά δεδομένα', 'Weibull Καμπύλη');
text(25,0.05, sprintf('k = %.2f', k),'FontSize', 13)
text(25,0.045, sprintf('C = %.2f', C),'FontSize', 13)
pcname = getenv('COMPUTERNAME'); 
text(-4,-0.005,'Angelos Theologou')
text(-4,-0.01,pcname)
grid on;

saveas(gcf, 'Weibull.png');