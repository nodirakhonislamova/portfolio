
clear; clc; close all

% bridge dimensions
L = 12;
a = 2;
heights = 2:0.25:3;
names = 'ABCDEFGHIJKL';

mem = [1 2; 2 3; 3 4; 4 5; 5 6; 6 7;
       8 9; 9 10; 10 11; 11 12;
       2 8; 3 9; 4 10; 5 11; 6 12;
       8 3; 9 4; 11 4; 12 5; 1 8; 7 12];

m = size(mem,1);
j = 12;

for i = 1:m
    member{i,1} = names(mem(i,:));
end

% material properties
E = [200e9 69e9];
Sy = [250e6 276e6];
rho = [7850 2700];

% square tubes, width and thickness in mm
sections = [20 2; 25 2; 30 2; 40 2; 40 3;
            50 3; 55 3; 60 3; 70 4; 80 4; 100 5];

b = sections(:,1)/1000;
t = sections(:,2)/1000;

Ac = b.^2-(b-2*t).^2;
Ic = (b.^4-(b-2*t).^4)/12;

% pedestrian load on one truss
P = zeros(24,1);
P(2:2:14) = -15000/L*a;
P([2 14]) = P([2 14])/2;

% initial material comparison at 2.5 m
[C,len,~] = geometry(2.5,mem);
F = C\(-P);
N = F(1:m);

for k = 1:2
    Amin = 2*abs(N)/Sy(k);
    Imin = zeros(m,1);
    c = N < -1e-6;
    Imin(c) = 2*abs(N(c)).*len(c).^2/(pi^2*E(k));

    for i = 1:m
        s = find(Ac >= Amin(i) & Ic >= Imin(i),1);
        if isempty(s)
            error('No suitable section')
        end
        mass(i,k) = rho(k)*Ac(s)*len(i);
    end
end

disp('Initial material comparison, both trusses (kg)')
disp(array2table(2*sum(mass), ...
    'VariableNames',{'Steel','Aluminum'}))

figure
bar(2*sum(mass),0.5)
set(gca,'XTickLabel',{'Steel','Aluminum'})
ylabel('Mass of both trusses (kg)')
title('Material comparison at h = 2.5 m')
grid on
saveas(gcf,'material_comparison.png')

% aluminum height comparison
mass_h = nan(5,1);
fs_h = nan(5,1);
def_h = nan(5,1);
designs = cell(5,1);

for k = 1:length(heights)

    [C,len,xy] = geometry(heights(k),mem);
    id = ones(m,1);

    % virtual forces for vertical deflection
    V = zeros(24,j);
    V(2:2:end,:) = eye(j);
    n = C\V;
    n = n(1:m,:);

    for it = 1:100

        A = Ac(id);
        I = Ic(id);
        mass_a = rho(2)*A.*len;
        Pnew = P;

        % self weight split between member ends
        for i = 1:m
            nodes = 2*mem(i,:);
            Pnew(nodes) = Pnew(nodes)-mass_a(i)*9.81/2;
        end

        F = C\(-Pnew);
        N = F(1:m);
        c = N < -1e-6;

        stress = abs(N)./A;
        FSy = Sy(2)./max(stress,1e-10);
        FSb = inf(m,1);
        FSb(c) = pi^2*E(2)*I(c)./ ...
                 (len(c).^2.*abs(N(c)));

        FS = min(FSy,FSb);
        slender = len./sqrt(I./A);

        limit = 300*ones(m,1);
        limit(c) = 200;

        def = n'*(N.*len./(E(2)*A));
        dmax = max(abs(def));

        bad = FS < 2 | slender > limit;

        if ~any(bad) && dmax <= 0.025
            mass_h(k) = 2*sum(mass_a);
            fs_h(k) = min(FS);
            def_h(k) = dmax*1000;

            designs{k} = {xy,len,N,id,stress,FSy,FSb,...
                         FS,slender,limit,mass_a,F};
            break
        end

        if ~any(bad)
            bad = id < size(sections,1);
        end

        if ~any(bad) || any(id(bad)>=size(sections,1))
            break
        end

        id(bad) = id(bad)+1;
    end
end

% choose lightest valid design
results = table(heights',mass_h,fs_h,def_h,...
    'VariableNames',{'Height_m','Mass_kg','Min_FS','Deflection_mm'});
disp(results)

valid = find(isfinite(mass_h));
if isempty(valid)
    error('No feasible design')
end

[~,idx] = min(mass_h(valid));
best = valid(idx);

[xy,len,N,id,stress,FSy,FSb,FS,slender,limit,mass_a,F] ...
    = deal(designs{best}{:});

fprintf('Selected height = %.2f m\n',heights(best))
fprintf('Total mass = %.2f kg\n',mass_h(best))
disp('Reactions (kN)')
disp(F(m+1:end)/1000)

final = table(member,len,N/1000,sections(id,1),...
    sections(id,2),stress/1e6,FSy,FSb,FS,slender,limit,mass_a,...
    'VariableNames',{'Member','Length_m','Force_kN',...
    'Width_mm','Thickness_mm','Stress_MPa','Yield_FS',...
    'Buckling_FS','Minimum_FS','Slenderness','Limit','Mass_kg'});

disp(final)
writetable(results,'aluminum_height_comparison.csv')
writetable(final,'aluminum_final_members.csv')

% plots
figure
plot(heights,mass_h,'-o','LineWidth',1.5)
xlabel('Height (m)')
ylabel('Mass of both trusses (kg)')
grid on
saveas(gcf,'aluminum_mass_vs_height.png')

figure
plot(heights,def_h,'-s','LineWidth',1.5)
yline(25,'--r')
xlabel('Height (m)')
ylabel('Maximum deflection (mm)')
grid on
saveas(gcf,'aluminum_deflection_vs_height.png')

figure
hold on
for i = 1:m
    p = xy(mem(i,:),:);
    col = [0.2 0.4 0.7];
    if N(i)<0
        col = [0.8 0.2 0.2];
    end
    plot(p(:,1),p(:,2),'Color',col,'LineWidth',2)
end

for i = 1:j
    text(xy(i,1),xy(i,2)+0.1,names(i))
end

axis equal
grid on
xlabel('Length (m)')
ylabel('Height (m)')
title('Final Pratt truss')
saveas(gcf,'aluminum_final_truss.png')

% geometry and equilibrium matrix
function [C,len,xy] = geometry(h,mem)

xy = [(0:2:12)' zeros(7,1);
      (2:2:10)' h*ones(5,1)];

m = size(mem,1);
C = zeros(24,m+3);
len = zeros(m,1);

for i = 1:m
    p = mem(i,1);
    q = mem(i,2);

    v = xy(q,:)-xy(p,:);
    len(i) = norm(v);
    u = v/len(i);

    C(2*p-1:2*p,i) = u';
    C(2*q-1:2*q,i) = -u';
end

C(1,m+1) = 1;
C(2,m+2) = 1;
C(14,m+3) = 1;

if rank(C) < 24
    error('Unstable truss')
end
end
