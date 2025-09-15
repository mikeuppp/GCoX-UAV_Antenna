function varargout = GCoX(varargin)
% Edit the above text to modify the response to help GCoX

% Last Modified by GUIDE v2.5 03-Aug-2025 03:06:38

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @GCoX_OpeningFcn, ...
                   'gui_OutputFcn',  @GCoX_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end
% End initialization code - DO NOT EDIT

% --- Executes just before GCoX is made visible.
function GCoX_OpeningFcn(hObject, ~, handles, varargin)
% Choose default command line output for GCoX
handles.output = hObject;
imshow('aeroXess_Logo.jpg', 'Parent', handles.axes1);
% Update handles structure
guidata(hObject, handles);

% UIWAIT makes GCoX wait for user response (see UIRESUME)
% uiwait(handles.figure1);

% --- Outputs from this function are returned to the command line.
function varargout = GCoX_OutputFcn(~, ~, handles) 
% Get default command line output from handles structure
varargout{1} = handles.output;

% --- Executes on button press in define.
function define_Callback(hObject, ~, handles)
defaultdir = getappdata(0, 'LastDefineValue');
% defaultdir = [];
selectedFolder = uigetdir(defaultdir, 'Select a folder');
[upperDir, ~, ~] = fileparts(selectedFolder);
handles.defdir = selectedFolder;
setappdata(0, 'LastDefineValue', upperDir);
guidata(hObject, handles);

% --- Executes on button press in selectCo.
function selectCo_Callback(hObject, ~, handles)
[file, location] = uigetfile('*.txt', 'Select Co-polar nfm File', handles.defdir);
directory = strcat(location, file);
handles.Cofile = directory;
handles.Coname = file;
set(handles.nameCo, 'String', file);
% % Extract the 8-digit frequency number (e.g., 46000000)
% freq = regexp(file, 'nfm-(\d{8})', 'tokens');
% handles.freq = freq{1}{1};
% % Extract the rest of the string after 'nfm-46000000_'
% rest = regexp(file, 'nfm-\d{8}_(.+)\.txt', 'tokens');
% handles.suffix = rest{1}{1};
guidata(hObject, handles);

% --- Executes on button press in selectX.
function selectX_Callback(hObject, ~, handles)
[file, location] = uigetfile('*.txt', 'Select X-polar nfm File', handles.defdir);
directory = strcat(location, file);
handles.Xfile = directory;
handles.Xname = file;
set(handles.nameX, 'String', file);
guidata(hObject, handles);

% --- Executes on button press in execute.
function execute_Callback(hObject, ~, handles)
set(handles.status, 'String', 'Running...');
drawnow;
data1 = readmatrix(handles.Cofile, 'NumHeaderLines', 1, 'Delimiter', '\t');
data2 = readmatrix(handles.Xfile,  'NumHeaderLines', 1, 'Delimiter', '\t');
n1 = sum(data1(:, 7) == 1); n2 = sum(data2(:, 7) == 1);
% n = min(n1, n2);
data = [data1(1:n1, :); data2(1:n2, :)];
handles.dataVal = data;
set(handles.status, 'String', 'Completed...');
disp("FIAFTA nfm file processing successfully.");
guidata(hObject, handles);

% --- Executes on button press in save.
function save_Callback(hObject, ~, handles)
data = handles.dataVal; n = length(data)/2;
[~, name0, ~] = fileparts(handles.Coname);
currentTime = datetime('now');
currentTimeString = char(currentTime, 'yyyy-MM-dd_HH-mm');
filename = strcat(currentTimeString, '_', name0, '.nfm');
[file, path] = uiputfile('*.txt', 'Save As', fullfile(handles.defdir, filename));
full_file_path = strcat(path, file);
if exist(full_file_path, 'file')==1
    delete(full_file_path);
end
for i = 1:n
    fid = fopen(full_file_path, 'a');
    fprintf(fid, '%.5e\t%.5e\t%.5e\t%.5e\t%.5e\t%.5e\t%d\t%d\t%.5e\t%.5e\t\n', data(i, 1), data(i, 2), ...
        data(i, 3), data(i, 4), data(i, 5), data(i, 6), 1, data(i, 8), data(i, 9), data(i, 10));
    fclose(fid);
end
for i = 1:n
    fid = fopen(full_file_path, 'a');
    fprintf(fid, '%.5e\t%.5e\t%.5e\t%.5e\t%.5e\t%.5e\t%d\t%d\t%.5e\t%.5e\t\n', data(n+i, 1), data(n+i, 2), ...
        data(n+i, 3), data(n+i, 4), data(n+i, 5), data(n+i, 6), 2, data(n+i, 8), data(n+i, 9), data(n+i, 10));
    fclose(fid);
end
disp("FIAFTA nfm file saved successfully.");
guidata(hObject, handles);

function nameCo_Callback(hObject, ~, handles)
guidata(hObject, handles);

% --- Executes during object creation, after setting all properties.
function nameCo_CreateFcn(hObject, ~, handles)
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end
guidata(hObject, handles);

function nameX_Callback(hObject, ~, handles)
guidata(hObject, handles);

% --- Executes during object creation, after setting all properties.
function nameX_CreateFcn(hObject, ~, handles)
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end
guidata(hObject, handles);
